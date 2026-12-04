import Foundation

/// The onboarding's top goal. The raw value is what the onboarding stores.
enum FitnessGoal: String, CaseIterable, Sendable {
    case buildMuscle = "muscle"
    case loseWeight = "lose"
    case consistency = "consistent"
    case ranks = "ranks"
    case stronger = "stronger"

    /// Where the target weight starts before the user moves the ruler: a little up to build
    /// muscle, down to lose weight, and the current weight for everything else.
    var defaultTargetOffsetKg: Double {
        switch self {
        case .buildMuscle: 3
        case .loseWeight: -5
        case .consistency, .ranks, .stronger: 0
        }
    }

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
