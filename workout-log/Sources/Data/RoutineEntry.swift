import Foundation
import SwiftData

/// One exercise in a routine, with how many sets a workout starts it with.
@Model
final class RoutineEntry {
    /// A built-in slug from `ExerciseLibrary` or a custom exercise's slug.
    var exerciseID: String
    var position: Int
    var targetSets: Int
    var routine: Routine?

    init(exerciseID: String, position: Int, targetSets: Int) {
        self.exerciseID = exerciseID
        self.position = position
        self.targetSets = targetSets
    }
}
