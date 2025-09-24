import SwiftUI

public struct VoiceRecordView: View {
    @ObservedObject var flow: ContentCreationFlow
    @StateObject private var viewModel = VoiceRecordViewModel()
    var onNext: () -> Void
    var onCancel: () -> Void

    @State private var pulse: CGFloat = 0.8
    @FocusState private var isEditorFocused: Bool

    private let controlSize: CGFloat = 76

    public init(flow: ContentCreationFlow,
                onNext: @escaping () -> Void,
                onCancel: @escaping () -> Void) {
        self.flow = flow
        self.onNext = onNext
        self.onCancel = onCancel
    }

    public var body: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            Spacer()

            contentView

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignTokens.Colors.background.ignoresSafeArea())
        .onAppear {
            pulse = 1.1
            Task {
                await viewModel.stopRecording()
                await viewModel.startRecording()
            }
        }
        .onDisappear {
            Task {
                await viewModel.stopRecording()
            }
        }
        .alert("recording_error", isPresented: Binding<Bool>(
            get: { viewModel.errorMessage != nil },
            set: { newValue in
                if !newValue {
                    viewModel.resetError()
                }
            }
        )) {
            Button("OK") {
                viewModel.resetError()
            }
        } message: {
            if let message = viewModel.errorMessage {
                Text(message)
            }
        }
        .safeAreaInset(edge: .bottom) {
            controlsInset
        }
    }

    @ViewBuilder
    private var contentView: some View {
        switch viewModel.phase {
        case .finished:
            transcriptEditor
        case .processing:
            EmptyView()
        default:
            microphoneAnimation
        }
    }

    @ViewBuilder
    private var controlsInset: some View {
        switch viewModel.phase {
        case .recording:
            recordingControls(showSpinner: false)
                .padding(.horizontal, DesignTokens.Spacing.lg)
                .padding(.bottom, DesignTokens.Spacing.xl)
        case .processing:
            recordingControls(showSpinner: true)
                .padding(.horizontal, DesignTokens.Spacing.lg)
                .padding(.bottom, DesignTokens.Spacing.xl)
        case .finished:
            nextButton
                .padding(.horizontal, DesignTokens.Spacing.lg)
                .padding(.bottom, DesignTokens.Spacing.xl)
        default:
            EmptyView()
        }
    }

    private var microphoneAnimation: some View {
        ZStack {
            Circle()
                .fill(flow.platform.config.gradient)
                .frame(width: 220, height: 220)
                .opacity(0.35)
                .scaleEffect(pulse)
                .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: pulse)

            Circle()
                .stroke(Color.white.opacity(0.3), lineWidth: 6)
                .frame(width: 180, height: 180)

            Image(systemName: "mic.fill")
                .font(.system(size: 64, weight: .bold))
                .foregroundColor(.white)
        }
    }

    private func recordingControls(showSpinner: Bool) -> some View {
        HStack {
            if showSpinner {
                Color.clear
                    .frame(width: controlSize, height: controlSize)
            } else {
                controlButton(iconName: "xmark") {
                    Task {
                        await viewModel.cancelRecording()
                        onCancel()
                    }
                }
            }

            Spacer()

            if showSpinner {
                controlCircle(background: .white, border: Color.white.opacity(0.25)) {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.black)
                }
            } else {
                controlButton(iconName: "checkmark") {
                    Task {
                        await viewModel.finalizeRecording()
                    }
                }
            }

            Spacer()

            Color.clear
                .frame(width: controlSize, height: controlSize)
        }
    }

    private var nextButton: some View {
        HStack {
            Spacer()
            Button(action: proceedToNext) {
                Text("Next")
                    .font(DesignTokens.Typography.bodyFont(.large))
                    .foregroundColor(.black)
                    .padding(.horizontal, DesignTokens.Spacing.xl)
                    .padding(.vertical, DesignTokens.Spacing.md)
                    .background(Color.white)
                    .clipShape(Capsule())
            }
            .disabled(viewModel.transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(viewModel.transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.6 : 1.0)
        }
    }

    private var transcriptEditor: some View {
        TextEditor(text: transcriptBinding)
            .focused($isEditorFocused)
            .scrollContentBackground(.hidden)
            .padding(DesignTokens.Spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radii.lg, style: .continuous)
                    .fill(DesignTokens.Colors.surface.opacity(0.8))
            )
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.Radii.lg, style: .continuous)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .onTapGesture {
                isEditorFocused = true
            }
    }

    private func controlButton(iconName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            let isCheckmark = iconName == "checkmark"
            let background = isCheckmark ? Color.white : Color.white.opacity(0.15)
            let border = isCheckmark ? nil : Color.white.opacity(0.25)
            controlCircle(background: background, border: border) {
                Image(systemName: iconName)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(isCheckmark ? .black : .white)
            }
        }
        .buttonStyle(.plain)
    }

    private func controlCircle<Content: View>(background: Color,
                                              border: Color?,
                                              @ViewBuilder content: () -> Content) -> some View {
        Circle()
            .fill(background)
            .overlay(
                Circle()
                    .stroke(border ?? .clear, lineWidth: border == nil ? 0 : 1)
            )
            .frame(width: controlSize, height: controlSize)
            .overlay(content())
    }

    private var transcriptBinding: Binding<String> {
        Binding(
            get: { viewModel.transcript },
            set: { viewModel.updateTranscript($0) }
        )
    }

    private func proceedToNext() {
        Task { @MainActor in
            let text = viewModel.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return }
            flow.typedText = text
            await viewModel.stopRecording()
            onNext()
        }
    }
}

struct VoiceRecordView_Previews: PreviewProvider {
    static var previews: some View {
        let flow = ContentCreationFlow(platform: PlatformService().availablePlatforms().first!)
        VoiceRecordView(flow: flow,
                        onNext: {},
                        onCancel: {})
            .preferredColorScheme(.dark)
    }
}
