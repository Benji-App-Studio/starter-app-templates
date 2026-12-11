import Foundation

/// Onboarding step 3. Shown on Home and in Profile, and picks what "Help me choose" suggests first.
enum MainGoal: String, ChatChoice, Codable, Sendable {
    case health, aches, splits, flexibility, performance, stiffness, young, stress, happier

    var title: String {
        switch self {
        case .health: "Improve health"
        case .aches: "Alleviate body aches"
        case .splits: "Achieve the splits"
        case .flexibility: "Reach flexibility goals"
        case .performance: "Improve fitness performance"
        case .stiffness: "Release stiffness"
        case .young: "Stay young"
        case .stress: "Reduce stress"
        case .happier: "Feel happier"
        }
    }
}

extension MainGoal {
    /// The class category "Help me choose" opens on.
    var category: ClassCategory {
        switch self {
        case .health, .young, .happier: .mobility
        case .aches, .stiffness: .backCare
        case .splits: .splits
        case .flexibility: .flexibility
        case .performance: .recovery
        case .stress: .relax
        }
    }
}
