import Foundation

/// The onboarding's top goal. The raw value is what the onboarding stores.
enum FitnessGoal: String, CaseIterable, Sendable {
    case buildMuscle = "muscle"
    case loseWeight = "lose"
    case consistency = "consistent"
    case ranks = "ranks"
    case stronger = "stronger"

    /// Ends the commit sentence: "…so that I can {phrase}".
    var phrase: String {
        switch self {
        case .buildMuscle: "build muscle"
        case .loseWeight: "lose weight and get lean"
        case .consistency: "train consistently"
        case .ranks: "climb the ranks"
        case .stronger: "get stronger"
        }
    }
}
