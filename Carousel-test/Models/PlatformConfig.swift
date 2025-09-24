import SwiftUI

/// UI configuration for a platform card.
public struct PlatformConfig: Equatable, Hashable {
    public let titleKey: String
    public let subtitleKey: String
    public let logoAssetName: String
    public let gradient: LinearGradient
    public let overlayOpacity: Double
    public let buttonGeneralSize: CGFloat
    public let buttonMicrophoneSize: CGFloat

    public init(titleKey: String,
                subtitleKey: String,
                logoAssetName: String,
                gradient: LinearGradient,
                overlayOpacity: Double = 0.18,
                buttonGeneralSize: CGFloat = 56,
                buttonMicrophoneSize: CGFloat = 56) {
        self.titleKey = titleKey
        self.subtitleKey = subtitleKey
        self.logoAssetName = logoAssetName
        self.gradient = gradient
        self.overlayOpacity = overlayOpacity
        self.buttonGeneralSize = buttonGeneralSize
        self.buttonMicrophoneSize = buttonMicrophoneSize
    }
    
    public static func == (lhs: PlatformConfig, rhs: PlatformConfig) -> Bool {
        lhs.titleKey == rhs.titleKey &&
        lhs.subtitleKey == rhs.subtitleKey &&
        lhs.logoAssetName == rhs.logoAssetName &&
        lhs.overlayOpacity == rhs.overlayOpacity
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(titleKey)
        hasher.combine(subtitleKey)
        hasher.combine(logoAssetName)
        hasher.combine(overlayOpacity)
    }
}

