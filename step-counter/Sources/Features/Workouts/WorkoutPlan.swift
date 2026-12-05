import Foundation

/// What the person picked before starting: the kind of workout and an optional goal.
struct WorkoutPlan: Identifiable, Hashable {
    let id = UUID()
    let kind: WorkoutKind
    let goal: WorkoutGoalKind
    /// Steps, kcal, minutes, or distance in the profile's unit.
    let goalValue: Double
}
