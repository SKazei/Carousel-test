import Foundation
import SwiftUI

/// Protocol for providing available platforms and actions.
public protocol PlatformServiceProtocol {
    func availablePlatforms() -> [Platform]
}

/// Default provider for platform configs. Extend with new platforms as needed.
public final class PlatformService: PlatformServiceProtocol {
    public init() {}

    public func availablePlatforms() -> [Platform] {
        [
            makeLinkedIn(),
            makeInstagram(),
            // TODO: Add new platform here
        ]
    }

    private func makeLinkedIn() -> Platform {
        let gradient = LinearGradient(
            colors: [
                Color(hex: "#0E76A8"), // LinkedIn blue
                Color(hex: "#004182")
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        let config = PlatformConfig(
            titleKey: "create_title_linkedin",
            subtitleKey: "create_subtitle_linkedin",
            logoAssetName: "logo_linkedin",
            gradient: gradient,
            overlayOpacity: 0.15,
            buttonGeneralSize: 56,
            buttonMicrophoneSize: 72
        )
        return Platform(type: .linkedin, config: config)
    }

    private func makeInstagram() -> Platform {
        let gradient = LinearGradient(
            colors: [
                Color(hex: "#F58529"), // orange
                Color(hex: "#DD2A7B"), // magenta
                Color(hex: "#8134AF"), // purple
                Color(hex: "#515BD4")  // blue
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        let config = PlatformConfig(
            titleKey: "create_title_instagram",
            subtitleKey: "create_subtitle_instagram",
            logoAssetName: "logo_instagram",
            gradient: gradient,
            overlayOpacity: 0.2,
            buttonGeneralSize: 56,
            buttonMicrophoneSize: 56
        )
        return Platform(type: .instagram, config: config)
    }
}

/// Mock provider for previews and tests; can be swapped with real data source.
public final class MockPlatformService: PlatformServiceProtocol {
    public init() {}

    public func availablePlatforms() -> [Platform] {
        PlatformService().availablePlatforms()
    }
}
