import Foundation
import SwiftData

/// The fields the personal-record rule reads, so the live table can test a set before saving it.
struct RecordCandidate {
    let id: PersistentIdentifier
    let exerciseID: String
    let weightKg: Double?
    let reps: Int?
    let completed: Bool

    init(_ set: WorkoutSet) {
        id = set.persistentModelID
        exerciseID = set.exerciseID
        weightKg = set.weightKg
        reps = set.reps
        completed = set.completed
    }

    init(id: PersistentIdentifier, exerciseID: String, weightKg: Double?, reps: Int?, completed: Bool) {
        self.id = id
        self.exerciseID = exerciseID
        self.weightKg = weightKg
        self.reps = reps
        self.completed = completed
    }
}
