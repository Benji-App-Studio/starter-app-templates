import Foundation

extension MuscleGroup {
    /// The glyph that stands in for an exercise of this muscle group.
    var symbol: String {
        switch self {
        case .chest: "figure.strengthtraining.traditional"
        case .back: "figure.rower"
        case .shoulders: "figure.arms.open"
        case .arms: "dumbbell.fill"
        case .legs: "figure.step.training"
        case .core: "figure.core.training"
        }
    }
}
