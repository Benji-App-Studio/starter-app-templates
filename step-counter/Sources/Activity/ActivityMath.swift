import Foundation

/// Estimates that turn steps into the other numbers. Simple on purpose, and the same everywhere.
enum ActivityMath {
    /// Active kcal for a number of steps at a body weight: about 0.5 kcal per kg per 1,000 steps.
    static func calories(steps: Int, weightKg: Double) -> Int {
        Int((Double(steps) * weightKg * 0.0005).rounded())
    }

    /// kcal for a workout over a distance.
    static func calories(meters: Double, weightKg: Double, kind: WorkoutKind) -> Int {
        Int((meters / 1000 * weightKg * kind.energyFactor).rounded())
    }

    /// Distance in meters when the sensor gave none, from the stride length.
    static func distance(steps: Int, strideMeters: Double) -> Double {
        Double(steps) * strideMeters
    }

    /// A first goal: the goal's suggestion, nudged towards the recent average so it is reachable.
    static func suggestedGoal(for goal: MainGoal?, recentAverage: Int) -> Int {
        let base = (goal ?? .trackSteps).suggestedSteps
        guard recentAverage > 0 else { return base }
        let blended = (base + recentAverage * 12 / 10) / 2
        return max(Profile.Defaults.stepGoalRange.lowerBound, (blended / 500) * 500)
    }
}
