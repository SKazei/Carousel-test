import SwiftUI

public struct ChooseStyleView: View {
    @ObservedObject var flow: ContentCreationFlow
    var onNext: () -> Void

    @Environment(\.dismiss) private var dismiss

    public init(flow: ContentCreationFlow, onNext: @escaping () -> Void) {
        self.flow = flow
        self.onNext = onNext
    }

    public var body: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            topSection

            styleList
                .padding(.horizontal, DesignTokens.Spacing.lg)

            Spacer()

            nextButton
                .padding(.horizontal, DesignTokens.Spacing.lg)
                .padding(.bottom, DesignTokens.Spacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignTokens.Colors.background.ignoresSafeArea())
    }

    private var topSection: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
            Text("Choose content style")
                .font(DesignTokens.Typography.subtitleFont(.large))
                .foregroundColor(.white)
                .frame(width: .infinity, alignment: .center)

            Text("Select the style and purpose for your content. This helps AI craft the right format.")
                .font(DesignTokens.Typography.bodyFont(.large))
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.leading)
        }
        .padding(.horizontal, DesignTokens.Spacing.lg)
        .padding(.top, DesignTokens.Spacing.lg)
        .padding(.bottom, DesignTokens.Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(flow.platform.config.gradient)
    }

    private var styleList: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            ForEach(ContentStyle.allCases) { style in
                styleButton(for: style)
            }
        }
    }

    private func styleButton(for style: ContentStyle) -> some View {
        let isSelected = flow.selectedStyle == style
        return Button(action: { flow.selectedStyle = style }) {
            HStack(alignment: .center, spacing: DesignTokens.Spacing.md) {
                Image(systemName: style.systemName)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)

                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(style.title)
                        .font(DesignTokens.Typography.bodyFont(.large))
                        .foregroundColor(.white)
                    Text(style.description)
                        .font(DesignTokens.Typography.bodyFont(.large))
                        .foregroundColor(.white.opacity(0.7))
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .padding(.vertical, DesignTokens.Spacing.md)
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 45)
                    .fill(isSelected ? Color.white.opacity(0.2) : Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 45)
                    .stroke(isSelected ? Color.white : Color.white.opacity(0.12), lineWidth: isSelected ? 1.5 : 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var nextButton: some View {
        Button(action: onNext) {
            Text(LocalizedStringKey("type_next"))
                .font(DesignTokens.Typography.bodyFont(.large))
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, DesignTokens.Spacing.md)
                .foregroundColor(.black)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radii.lg, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(flow.selectedStyle == nil)
        .opacity(flow.selectedStyle == nil ? 0.5 : 1)
    }
}

struct ChooseStyleView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ChooseStyleView(flow: ContentCreationFlow(platform: PlatformService().availablePlatforms().first!), onNext: {})
        }
        .preferredColorScheme(.dark)
    }
}
