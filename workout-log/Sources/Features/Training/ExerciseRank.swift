import Foundation

/// One exercise's rank: the tier, how far it is toward the next one (0…1) and the best estimate behind it.
struct ExerciseRank: Identifiable, Hashable, Sendable {
    let exerciseID: String
    let muscle: MuscleGroup
    let tier: RankTier
    let progress: Double
    /// Best estimated 1RM in kg, or best reps for a rep standard.
    let best: Double

    var id: String { exerciseID }
}
