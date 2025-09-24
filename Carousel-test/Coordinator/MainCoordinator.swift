import Foundation
import SwiftUI
import Combine

/// Coordinates the content creation flow from the start screen.
public protocol MainCoordinating: AnyObject {
    func handleType(for platform: Platform)
    func handleSpeak(for platform: Platform)
    func handleSettings(for platform: Platform)
}

public final class MainCoordinator: ObservableObject, MainCoordinating {
    public enum Destination: Hashable {
        case voice
        case type
        case style
        case format
    }

    @Published public var navigationPath = NavigationPath()
    @Published public var contentFlow: ContentCreationFlow?

    public init() {}

    /// Starts a new content creation flow for the selected platform.
    public func startFlow(for platform: Platform) {
        contentFlow = ContentCreationFlow(platform: platform)
        navigationPath = NavigationPath()
    }

    /// Advances to the style selection step.
    public func goToChooseStyle() {
        navigationPath.append(Destination.style)
    }

    /// Advances to the format selection step.
    public func goToChooseFormat() {
        navigationPath.append(Destination.format)
    }

    /// Finalises the flow, persists data, and resets navigation state.
    public func finishFlow() {
        if let flow = contentFlow {
            saveFlow(flow)
        }
        contentFlow = nil
        navigationPath = NavigationPath()
    }

    /// Starts the flow for typed input and routes to the typing screen.
    public func handleType(for platform: Platform) {
        startFlow(for: platform)
        navigationPath.append(Destination.type)
    }

    /// Starts the flow for voice input.
    public func handleSpeak(for platform: Platform) {
        startFlow(for: platform)
        navigationPath.append(Destination.voice)
    }

    /// Placeholder for settings navigation.
    public func handleSettings(for platform: Platform) {
        debugPrint("Settings tapped for: \(platform.type.rawValue)")
    }

    /// Persists the flow result (placeholder implementation).
    private func saveFlow(_ flow: ContentCreationFlow) {
        debugPrint("Saved flow for platform: \(flow.platform.type.rawValue), text: \(flow.typedText), style: \(String(describing: flow.selectedStyle)), format: \(String(describing: flow.selectedFormat))")
    }
}


