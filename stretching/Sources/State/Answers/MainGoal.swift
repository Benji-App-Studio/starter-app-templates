import Foundation

/// Shown on Home and in Profile, and picks what "Help me choose" suggests first.
enum MainGoal: String, AnswerChoice, Codable, Sendable {
    case health, aches, splits, flexibility, performance, stiffness, young, stress, happier

    var title: String {
        switch self {
        case .health: "Feel healthier"
        case .aches: "Ease my aches"
        case .splits: "Do the splits"
        case .flexibility: "Get more flexible"
        case .performance: "Perform better"
        case .stiffness: "Feel less stiff"
        case .young: "Stay young"
        case .stress: "Less stress"
        case .happier: "Feel happier"
        }
    }

    /// The pose Noa takes when you choose this.
    var art: String {
        switch self {
        case .health: "noa-side-bend"
        case .aches: "noa-child-pose"
        case .splits: "noa-front-split"
        case .flexibility: "noa-forward-fold"
        case .performance: "noa-down-dog"
        case .stiffness: "noa-cobra"
        case .young: "noa-triangle"
        case .stress: "noa-knees-to-chest"
        case .happier: "noa-cheer"
        }
    }

    /// What she says to it.
    var reply: String {
        switch self {
        case .health: "Good. A little every day does the most."
        case .aches: "Then we go gently, and never into pain."
        case .splits: "I like it. The splits come with patience."
        case .flexibility: "Good. We go a little further each week."
        case .performance: "Good. Stretching goes well with hard training."
        case .stiffness: "Then we start slowly, and let you loosen up."
        case .young: "I like that. We keep all of you moving."
        case .stress: "Then we take it slow, with long breaths."
        case .happier: "I like that one. Let us make it easy."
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
