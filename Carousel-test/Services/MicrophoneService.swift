import Foundation
import AVFoundation
import Speech

public enum MicrophonePermissionStatus: Equatable {
    case granted
    case denied
    case notDetermined
}

public enum MicrophoneError: Error {
    case speechNotAuthorized
    case recordingFailed
    case recognizerUnavailable
}

// MARK: - Protocol
public protocol MicrophoneServiceProtocol: AnyObject {
    func requestPermission() async -> MicrophonePermissionStatus
    func requestSpeechPermission() async -> Bool
    func startRecording() async throws -> String
    func stopRecording(cancelTask: Bool) async
}

// MARK: - Implementation
public final class MicrophoneService: NSObject, MicrophoneServiceProtocol {

    private let audioActor = AudioActor()
    private let speechRecognizer = SFSpeechRecognizer()

    public override init() {
        super.init()
    }

    // MARK: Permissions
    public func requestPermission() async -> MicrophonePermissionStatus {
        if #available(iOS 17.0, *) {
            switch AVAudioApplication.shared.recordPermission {
            case .granted:
                return .granted
            case .denied:
                return .denied
            case .undetermined:
                let granted = await withCheckedContinuation { continuation in
                    AVAudioApplication.requestRecordPermission { allowed in
                        continuation.resume(returning: allowed)
                    }
                }
                return granted ? .granted : .denied
            @unknown default:
                return .denied
            }
        } else {
            switch AVAudioSession.sharedInstance().recordPermission {
            case .granted:
                return .granted
            case .denied:
                return .denied
            case .undetermined:
                let granted = await withCheckedContinuation { continuation in
                    AVAudioSession.sharedInstance().requestRecordPermission { allowed in
                        continuation.resume(returning: allowed)
                    }
                }
                return granted ? .granted : .denied
            @unknown default:
                return .denied
            }
        }
    }

    public func requestSpeechPermission() async -> Bool {
        let status = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { authStatus in
                continuation.resume(returning: authStatus)
            }
        }
        return status == .authorized
    }

    // MARK: Recording
    public func startRecording() async throws -> String {
        try await audioActor.stopRecording(cancelTask: true)

        guard await !audioActor.isEngineRunning else { return "" }

        try await audioActor.configureAudioSession()

        let request = try await audioActor.makeRecognitionRequest()
        try await audioActor.installAudioTap(for: request)
        try await audioActor.startEngine()

        guard let speechRecognizer else {
            try await audioActor.stopRecording(cancelTask: true)
            throw MicrophoneError.recognizerUnavailable
        }


        return try await withCheckedThrowingContinuation { continuation in
            Task {
                await audioActor.setRecognitionTask(
                    speechRecognizer.recognitionTask(with: request) { [weak self] result, error in
                        guard let self else { return }

                        if let error {
                            Task {
                                try? await self.audioActor.stopRecording(cancelTask: true)
                            }
                            continuation.resume(throwing: error)
                            return
                        }

                        if let result, result.isFinal {
                            let transcript = result.bestTranscription.formattedString
                            Task {
                                try? await self.audioActor.stopRecording(cancelTask: false)
                                continuation.resume(returning: transcript)
                            }
                        }
                    }
                )
            }
        }
    }

    public func stopRecording(cancelTask: Bool) async {
        try? await audioActor.stopRecording(cancelTask: cancelTask)
    }
}

// MARK: - Private AudioActor
private actor AudioActor {

    private let audioEngine = AVAudioEngine()
    private var recognitionTask: SFSpeechRecognitionTask?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var audioTapInstalled = false

    var isEngineRunning: Bool {
        audioEngine.isRunning
    }

    // MARK: Session & Engine

    func configureAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            throw MicrophoneError.recordingFailed
        }
    }

    func startEngine() throws {
        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            throw MicrophoneError.recordingFailed
        }
    }

    func stopRecording(cancelTask: Bool) throws {
        audioEngine.stop()

        if audioTapInstalled {
            audioEngine.inputNode.removeTap(onBus: 0)
            audioTapInstalled = false
        }

        recognitionRequest?.endAudio()

        if cancelTask {
            recognitionTask?.cancel()
        } else {
            recognitionTask?.finish()
        }

        recognitionTask = nil
        recognitionRequest = nil
    }

    // MARK: Recognition Setup
    func makeRecognitionRequest() throws -> SFSpeechAudioBufferRecognitionRequest {
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        if #available(iOS 13, *) {
            request.requiresOnDeviceRecognition = false
        }
        recognitionRequest = request
        return request
    }

    func installAudioTap(for request: SFSpeechAudioBufferRecognitionRequest) throws {
        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        if audioTapInstalled {
            inputNode.removeTap(onBus: 0)
        }

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }

        audioTapInstalled = true
    }

    func setRecognitionTask(_ task: SFSpeechRecognitionTask) {
        recognitionTask = task
    }
}
