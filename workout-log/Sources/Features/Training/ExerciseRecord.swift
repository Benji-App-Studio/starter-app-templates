import Foundation

/// An exercise's heaviest set, estimated max and how often it was trained.
struct ExerciseRecord: Identifiable {
    let exerciseID: String
    let bestWeightKg: Double
    let bestReps: Int
    let achievedAt: Date
    /// Epley estimate from the best checked set.
    let oneRepMaxKg: Double
    let sessions: Int

    var id: String { exerciseID }
}
