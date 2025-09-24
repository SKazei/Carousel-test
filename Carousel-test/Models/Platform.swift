import Foundation

/// Represents supported social platforms.
public struct Platform: Identifiable, Hashable {
    public let id: UUID
    public let type: PlatformType
    public let config: PlatformConfig

    public init(id: UUID = UUID(), type: PlatformType, config: PlatformConfig) {
        self.id = id
        self.type = type
        self.config = config
    }
}

/// All supported platforms. Extendable by adding new cases.
public enum PlatformType: String, CaseIterable, Codable {
    case linkedin
    case instagram
    // TODO: Add new platform here (e.g., tiktok, x, facebook)
}


