import Foundation

/// The onboarding goal. It picks the plan, the Today workout and the paywall headline.
enum Goal: String, CaseIterable, Identifiable {
    case loseWeight, getStrong, getFit

    var id: String { rawValue }

    var title: String {
        switch self {
        case .loseWeight: "Lose weight"
        case .getStrong: "Get strong"
        case .getFit: "Get fit"
        }
    }

    var subtitle: String {
        switch self {
        case .loseWeight: "Burn calories with fast circuits"
        case .getStrong: "Build muscle with bodyweight moves"
        case .getFit: "Feel healthier, move every week"
        }
    }

    var symbol: String {
        switch self {
        case .loseWeight: "flame.fill"
        case .getStrong: "dumbbell.fill"
        case .getFit: "heart.fill"
        }
    }

    var plan: WorkoutPlan { WorkoutPlan.forGoal(self) }
}
