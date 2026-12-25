import Foundation
import SwiftData

/// The fields the personal-record rule reads, so the live table can test a set before saving it.
struct RecordCandidate {
    let id: PersistentIdentifier
    let exerciseID: String
    let weightKg: Double?
    let reps: Int?
    let completed: Bool
    /// Table order (exercise position, then set number), so "the first set to reach the top weight" is the same everywhere.
    let order: Int

    init(_ set: WorkoutSet) {
        order = set.exercisePosition * 1_000 + set.setNumber
        id = set.persistentModelID
        exerciseID = set.exerciseID
        weightKg = set.weightKg
        reps = set.reps
        completed = set.completed
    }

    init(id: PersistentIdentifier, exerciseID: String, weightKg: Double?, reps: Int?, completed: Bool, order: Int = 0) {
        self.order = order
        self.id = id
        self.exerciseID = exerciseID
        self.weightKg = weightKg
        self.reps = reps
        self.completed = completed
    }
}
