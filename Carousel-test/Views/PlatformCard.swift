import SwiftUI

public struct PlatformCard: View {
    @ObservedObject private var viewModel: PlatformCardViewModel
    private let onType: (Platform) -> Void
    private let onSpeak: (Platform) -> Void
    private let onSettings: (Platform) -> Void

    public init(viewModel: PlatformCardViewModel,
                onType: @escaping (Platform) -> Void,
                onSpeak: @escaping (Platform) -> Void,
                onSettings: @escaping (Platform) -> Void) {
        self.viewModel = viewModel
        self.onType = onType
        self.onSpeak = onSpeak
        self.onSettings = onSettings
    }

    public var body: some View {
        ZStack {
            viewModel.platform.config.gradient
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radii.lg, style: .continuous))
                .overlay(
                    Color.black.opacity(viewModel.platform.config.overlayOpacity)
                        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radii.lg, style: .continuous))
                )

            VStack(spacing: DesignTokens.Spacing.sm) {
                Image(viewModel.platform.config.logoAssetName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 106, height: 30)
                    .accessibilityHidden(true)

                VStack(spacing: DesignTokens.Spacing.xs) {
                    Text(LocalizedStringKey(viewModel.platform.config.titleKey))
                        .font(DesignTokens.Typography.titleFont(.small))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Text(LocalizedStringKey(viewModel.platform.config.subtitleKey))
                        .font(DesignTokens.Typography.bodyFont(.large))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.leading)
                }
                .padding(.top, 20)
                Spacer()
                HStack(alignment: .bottom, spacing: DesignTokens.Spacing.md) {
                    actionButton(systemName: "pencil", titleKey: "action_type", size: viewModel.platform.config.buttonGeneralSize) {
                        onType(viewModel.platform)
                    }
                    actionButton(systemName: "mic.fill", titleKey: "action_speak", size: viewModel.platform.config.buttonMicrophoneSize) {
                        onSpeak(viewModel.platform)
                    }
                    actionButton(systemName: "slider.horizontal.3", titleKey: "action_settings", size: viewModel.platform.config.buttonGeneralSize) {
                        onSettings(viewModel.platform)
                    }
                }
            }
            .padding(DesignTokens.Spacing.xl)
        }
        .frame(maxWidth: .infinity, minHeight: 260, maxHeight: 400)
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radii.lg, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08))
        )
        .shadow(color: DesignTokens.Colors.shadow, radius: viewModel.isPressed ? 6 : DesignTokens.Elevation.card, x: 0, y: 8)
        .scaleEffect(viewModel.isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: viewModel.isPressed)
        .padding(.horizontal, DesignTokens.Spacing.xl)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(LocalizedStringKey(viewModel.platform.config.titleKey))
        .accessibilityHint(LocalizedStringKey(viewModel.platform.config.subtitleKey))
    }

    private func actionButton(systemName: String, titleKey: String, size: CGFloat, action: @escaping () -> Void) -> some View {
        ActionIconButton(
            systemName: systemName,
            label: NSLocalizedString(titleKey, comment: ""),
            action: action,
            size: size
        )
    }
}

// MARK: - Preview

struct PlatformCard_Previews: PreviewProvider {
    static var previews: some View {
        let service = PlatformService()
        let vm = PlatformCardViewModel(platform: service.availablePlatforms().first!)
        PlatformCard(viewModel: vm, onType: { _ in }, onSpeak: { _ in }, onSettings: { _ in })
            .preferredColorScheme(.dark)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}


