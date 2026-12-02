import Foundation

/// The choices Settings offers for the training preferences.
enum TrainingOptions {
    static let restSeconds = [30, 45, 60, 90, 120, 150, 180]
    static let defaultRestSeconds = 90
    static let weeklyGoals = Array(1...7)
    static let defaultWeeklyGoal = 3
    /// Sets added for an exercise picked into a routine or an empty workout.
    static let defaultSets = 3
    /// What the set-table fields accept, in display units.
    static let weightRange: ClosedRange<Double> = 0...999
    static let repsRange: ClosedRange<Double> = 0...200
    /// Target sets per exercise in the routine editor.
    static let targetSetsRange: ClosedRange<Double> = 1...10
    static let routineNameLimit = 40
    /// Longest name a custom exercise keeps; longer typed names are cut here when created.
    static let exerciseNameLimit = 40
    static let weeksPerYear = 52
}
