import SwiftUI

public struct TypeComposeView: View {
    private enum Constants {
        static let placeholderKey = "type_placeholder"
        static let titleKey = "type_title"
    }

    @ObservedObject var flow: ContentCreationFlow
    var onNext: () -> Void

    @Environment(\.dismiss) private var dismiss
    @FocusState private var isEditorFocused: Bool

    public init(flow: ContentCreationFlow, onNext: @escaping () -> Void) {
        self.flow = flow
        self.onNext = onNext
    }

    public var body: some View {
        VStack(spacing: DesignTokens.Spacing.lg) {
            header

            textEditor
                .padding(.horizontal, DesignTokens.Spacing.lg)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignTokens.Colors.background.ignoresSafeArea())
        .toolbar { keyboardToolbar }
        .navigationBarBackButtonHidden(true)
        .task {
            await MainActor.run {
                isEditorFocused = true
            }
        }
    }

    private var header: some View {
        ZStack {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(DesignTokens.Spacing.sm)
                        .contentShape(Rectangle())
                }
                Spacer()
            }

            HStack(spacing: DesignTokens.Spacing.xs) {
                Image(systemName: "pencil")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Text(LocalizedStringKey(Constants.titleKey))
                    .font(DesignTokens.Typography.subtitleFont(.large))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.lg)
    }

    private var textEditor: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $flow.typedText)
                .focused($isEditorFocused)
                .scrollContentBackground(.hidden)
                .foregroundColor(.white)
                .font(DesignTokens.Typography.bodyFont(.large))
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: DesignTokens.Radii.lg, style: .continuous)
                        .fill(DesignTokens.Colors.surface)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: DesignTokens.Radii.lg, style: .continuous)
                        .stroke(Color.white.opacity(0.08))
                )

            if flow.typedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(LocalizedStringKey(Constants.placeholderKey))
                    .foregroundColor(.white.opacity(0.4))
                    .font(DesignTokens.Typography.bodyFont(.large))
                    .padding(DesignTokens.Spacing.lg)
            }
        }
    }

    private var keyboardToolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button(LocalizedStringKey("type_next"), action: onNext)
                .font(.headline)
                .disabled(flow.typedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }
}

struct TypeComposeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            TypeComposeView(flow: ContentCreationFlow(platform: PlatformService().availablePlatforms().first!), onNext: {})
        }
        .preferredColorScheme(.dark)
    }
}
