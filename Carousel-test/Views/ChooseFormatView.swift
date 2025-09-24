import SwiftUI

public struct ChooseFormatView: View {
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

            formatList
                .padding(.horizontal, 6)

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
            Text("Choose format")
                    .font(DesignTokens.Typography.subtitleFont(.large))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .center)

            Text("Choose the format for your content. We will create it the way you prefer.")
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

    private var formatList: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            ForEach(ContentFormat.allCases) { format in
                formatButton(for: format)
            }
        }
    }

    private func formatButton(for format: ContentFormat) -> some View {
        let isSelected = flow.selectedFormat == format
        return Button(action: { flow.selectedFormat = format }) {
            HStack(alignment: .center, spacing: DesignTokens.Spacing.md) {
                Image(systemName: format.systemName)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(format.title)
                        .font(DesignTokens.Typography.bodyFont(.large))
                        .foregroundColor(.white)
                    Text(format.description)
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
                RoundedRectangle(cornerRadius: DesignTokens.Radii.lg)
                    .fill(isSelected ? Color.white.opacity(0.2) : Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.Radii.lg)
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
        .disabled(flow.selectedFormat == nil)
        .opacity(flow.selectedFormat == nil ? 0.5 : 1)
    }
}

struct ChooseFormatView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ChooseFormatView(flow: ContentCreationFlow(platform: PlatformService().availablePlatforms().first!), onNext: {})
        }
        .preferredColorScheme(.dark)
    }
}
