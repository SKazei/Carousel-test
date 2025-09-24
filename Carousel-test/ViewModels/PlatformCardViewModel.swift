import Combine
import Foundation

@MainActor
public final class PlatformCardViewModel: ObservableObject, Identifiable {

    public let id = UUID()
    public let platform: Platform

    @Published public var isPressed: Bool = false

    public init(platform: Platform) {
        self.platform = platform
    }
}


