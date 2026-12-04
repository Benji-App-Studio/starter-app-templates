import Foundation

/// A muscle group's rank: the average of its ranked exercises, rounded down, and how many of its
/// exercises are ranked.
struct MuscleRank: Identifiable, Hashable, Sendable {
    let muscle: MuscleGroup
    let tier: RankTier?
    let ranked: Int
    let total: Int

    var id: MuscleGroup { muscle }
}
