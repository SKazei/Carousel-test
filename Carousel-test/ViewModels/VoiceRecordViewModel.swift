import Foundation
import Combine

@MainActor
public final class VoiceRecordViewModel: ObservableObject {
    public enum Phase {
        case idle
        case recording
        case processing
        case finished
    }

    @Published public private(set) var phase: Phase = .idle
    @Published public private(set) var transcript: String = ""
    @Published public var errorMessage: String?

    private let microphoneService = MicrophoneService()

    public init() {
    }

    public func startRecording() async {
        guard phase == .idle else { return }

        let micStatus = await microphoneService.requestPermission()
        guard micStatus == .granted else {
            errorMessage = NSLocalizedString("microphone_access_denied", comment: "")
            return
        }
        
        let speechGranted = await microphoneService.requestSpeechPermission()
        guard speechGranted else {
            errorMessage = NSLocalizedString("speech_recognition_access_denied", comment: "")
            return
        }
        
        transcript = ""
        errorMessage = nil
        phase = .recording
        
        do {
            let text = try await microphoneService.startRecording()
            transcript = text
            phase = .finished
        } catch {
            errorMessage = NSLocalizedString("recording_failed", comment: "")
            phase = .idle
        }
    }

    public func stopRecording() async {
        await microphoneService.stopRecording(cancelTask: true)
        if phase != .finished {
            phase = .idle
        }
    }

    public func cancelRecording() async {
        await stopRecording()
        transcript = ""
    }

    public func finalizeRecording() async {
        guard phase == .recording else { return }
        phase = .processing
        await microphoneService.stopRecording(cancelTask: false)
    }

    public func updateTranscript(_ text: String) {
        guard phase == .finished else { return }
        transcript = text
    }

    public func resetError() {
        errorMessage = nil
    }
}
