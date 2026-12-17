import Foundation

/// What the person hopes the diary helps with, up to two, asked in onboarding. Shapes the home
/// journey's first suggestion.
enum Goal: String, CaseIterable, Identifiable, Sendable {
    case triggers, reliefs, understand, doctor

    var id: String { rawValue }

    var title: String {
        switch self {
        case .triggers: "Find my triggers"
        case .reliefs: "Find what helps me"
        case .understand: "Understand my headaches"
        case .doctor: "Talk with my doctor"
        }
    }

    /// The small illustration on its onboarding tile.
    var art: String {
        switch self {
        case .triggers: "art-goal-triggers"
        case .reliefs: "art-goal-helps"
        case .understand: "art-goal-understand"
        case .doctor: "art-goal-doctor"
        }
    }

    var symbol: String {
        switch self {
        case .triggers: "sparkle.magnifyingglass"
        case .reliefs: "hand.thumbsup"
        case .understand: "chart.bar.xaxis"
        case .doctor: "stethoscope"
        }
    }

    static let limit = 2
}
