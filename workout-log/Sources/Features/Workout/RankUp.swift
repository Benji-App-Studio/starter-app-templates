import Foundation

/// An exercise whose rank went up in the workout just finished: from nothing (its first rank) or a
/// lower tier.
struct RankUp: Identifiable {
    let exerciseID: String
    let name: String
    let from: RankTier?
    let to: RankTier

    var id: String { exerciseID }

    /// The exercises ranked higher with `workout` than without it, highest new tier first.
    static func changes(after workout: Workout, finished: [Workout], index: ExerciseIndex, bodyweightKg: Double) -> [RankUp] {
        let before = RankMath.exerciseRanks(in: finished.filter { $0 !== workout }, index: index, bodyweightKg: bodyweightKg)
        let after = RankMath.exerciseRanks(in: finished, index: index, bodyweightKg: bodyweightKg)
        let logged = Set(workout.completedSets.map(\.exerciseID))
        return after.values
            .filter { logged.contains($0.exerciseID) }
            .compactMap { rank in
                let old = before[rank.exerciseID]?.tier
                if let old, old >= rank.tier { return nil }
                return RankUp(exerciseID: rank.exerciseID, name: index.name(rank.exerciseID), from: old, to: rank.tier)
            }
            .sorted { $0.to == $1.to ? $0.name < $1.name : $0.to > $1.to }
    }
}
