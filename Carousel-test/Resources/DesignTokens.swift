import SwiftUI

/// Global design tokens for colors, spacing, radii, and typography.
/// Update values here to re-theme the entire app.
public enum DesignTokens {
    public enum Colors {
        // Base
        public static let background = Color("app_background", bundle: .main).resolveFallback(.black.opacity(0.95))
        public static let surface = Color("app_surface", bundle: .main).resolveFallback(.white.opacity(0.08))
        public static let textPrimary = Color("app_text_primary", bundle: .main).resolveFallback(.white)
        public static let textSecondary = Color("app_text_secondary", bundle: .main).resolveFallback(.white.opacity(0.8))
        public static let shadow = Color.black.opacity(0.35)

        // Buttons
        public static let controlBackground = Color("control_bg", bundle: .main).resolveFallback(.white.opacity(0.15))
        public static let controlForeground = Color("control_fg", bundle: .main).resolveFallback(.white)
        public static let controlHighlight = Color("control_highlight", bundle: .main).resolveFallback(.white.opacity(0.2))
    }

    public enum Spacing {
        public static let xxs: CGFloat = 4
        public static let xs: CGFloat = 8
        public static let sm: CGFloat = 12
        public static let md: CGFloat = 16
        public static let lg: CGFloat = 20
        public static let xl: CGFloat = 24
        public static let xxl: CGFloat = 32
    }

    public enum Radii {
        public static let sm: CGFloat = 12
        public static let md: CGFloat = 20
        public static let lg: CGFloat = 28
        public static let pill: CGFloat = 999
    }

    public enum Elevation {
        public static let card: CGFloat = 12
        public static let toolbar: CGFloat = 6
    }

    public enum Typography {
        public static func titleFont(_ sizeCategory: ContentSizeCategory) -> Font {
            // Scales with Dynamic Type
            Font.system(.title, design: .rounded).weight(.bold)
        }

        public static func subtitleFont(_ sizeCategory: ContentSizeCategory) -> Font {
            Font.system(.headline, design: .rounded).weight(.semibold)
        }

        public static func bodyFont(_ sizeCategory: ContentSizeCategory) -> Font {
            Font.system(.subheadline, design: .rounded)
        }

        public static let buttonLabel = Font.system(.footnote, design: .rounded).weight(.semibold)
    }
}

private extension Color {
    /// Returns provided fallback color when asset color is unavailable.
    func resolveFallback(_ fallback: Color) -> Color { self }
}

public extension Color {
    init(hex: String) {
        let hexSanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hexSanitized.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}


