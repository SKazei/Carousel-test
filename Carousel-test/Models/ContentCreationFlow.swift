import Foundation
import Combine

public enum ContentStyle: String, CaseIterable, Identifiable {
    case smartPick
    case tips
    case educate
    case caseStudy
    case announce
    case hotTake

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .smartPick: return "Smart pick"
        case .tips: return "Tips"
        case .educate: return "Educate"
        case .caseStudy: return "Case"
        case .announce: return "Announce"
        case .hotTake: return "Hot take"
        }
    }

    public var systemName: String {
        switch self {
        case .smartPick: return "sparkles"
        case .tips: return "lightbulb"
        case .educate: return "book"
        case .caseStudy: return "doc.richtext"
        case .announce: return "megaphone"
        case .hotTake: return "flame"
        }
    }

    public var description: String {
        switch self {
        case .smartPick: return "Let AI choose the best angle"
        case .tips: return "Share actionable advice"
        case .educate: return "Explain a concept clearly"
        case .caseStudy: return "Highlight a success story"
        case .announce: return "Promote news or launches"
        case .hotTake: return "Share a bold opinion"
        }
    }
}

public enum ContentFormat: String, CaseIterable, Identifiable {
    case textPost
    case carousel
    case hooks

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .textPost: return "Text post"
        case .carousel: return "Carousel"
        case .hooks: return "Hooks / Ideas"
        }
    }

    public var description: String {
        switch self {
        case .textPost: return "Single long-form caption"
        case .carousel: return "Multi-slide storytelling"
        case .hooks: return "Multiple angles in bullet form"
        }
    }

    public var systemName: String {
        switch self {
        case .textPost: return "text.alignleft"
        case .carousel: return "square.grid.2x2"
        case .hooks: return "list.bullet.rectangle"
        }
    }
}

public final class ContentCreationFlow: ObservableObject {
    @Published public var platform: Platform
    @Published public var typedText: String
    @Published public var selectedStyle: ContentStyle?
    @Published public var selectedFormat: ContentFormat?

    public init(platform: Platform,
                typedText: String = "",
                selectedStyle: ContentStyle? = nil,
                selectedFormat: ContentFormat? = nil) {
        self.platform = platform
        self.typedText = typedText
        self.selectedStyle = selectedStyle
        self.selectedFormat = selectedFormat
    }

    public func reset(for platform: Platform) {
        self.platform = platform
        typedText = ""
        selectedStyle = nil
        selectedFormat = nil
    }
}
