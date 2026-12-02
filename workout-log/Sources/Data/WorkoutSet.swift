import Foundation
import SwiftData

/// One row of the set table. Weight is stored in kilograms whatever the unit setting.
@Model
final class WorkoutSet {
    var exerciseID: String
    /// Order of the exercise within the workout.
    var exercisePosition: Int
    /// 1-based order within the exercise.
    var setNumber: Int
    var weightKg: Double?
    var reps: Int?
    var completed: Bool
    /// Saved when the workout is finished, by the same rule the live table uses.
    var isPR: Bool
    var workout: Workout?

    init(exerciseID: String, exercisePosition: Int, setNumber: Int, weightKg: Double? = nil, reps: Int? = nil) {
        self.exerciseID = exerciseID
        self.exercisePosition = exercisePosition
        self.setNumber = setNumber
        self.weightKg = weightKg
        self.reps = reps
        completed = false
        isPR = false
    }

    var volumeKg: Double {
        (weightKg ?? 0) * Double(reps ?? 0)
    }
}
