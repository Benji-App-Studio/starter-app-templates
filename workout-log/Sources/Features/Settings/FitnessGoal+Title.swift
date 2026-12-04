import Foundation

extension FitnessGoal {
    /// The goal as a short menu title in Settings.
    var title: String {
        switch self {
        case .buildMuscle: "Build muscle"
        case .loseWeight: "Lose weight"
        case .consistency: "Train consistently"
        case .ranks: "Climb the ranks"
        case .stronger: "Get stronger"
        }
    }
}
