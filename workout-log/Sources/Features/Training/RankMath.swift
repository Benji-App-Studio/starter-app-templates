import Foundation

/// Ranks from logged sets. An exercise is ranked once it has one completed set; its ratio is the best
/// estimated one-rep max (Epley, see `RecordMath.oneRepMax`) over body weight × its standard, or best
/// reps over the rep standard. Pure: no SwiftUI, no SwiftData writes.
enum RankMath {
    /// Exercises a user should rank before an overall rank shows ("Rank 10 more exercises").
    static let placementCount = 10

    static func exerciseRanks(in workouts: [Workout], index: ExerciseIndex, bodyweightKg: Double) -> [String: ExerciseRank] {
        var bestLoad: [String: Double] = [:]
        var bestReps: [String: Int] = [:]
        for workout in workouts where workout.finishedAt != nil {
            for set in workout.completedSets {
                let reps = set.reps ?? 0
                guard reps > 0 else { continue }
                if let weight = set.weightKg, weight > 0 {
                    bestLoad[set.exerciseID] = max(bestLoad[set.exerciseID] ?? 0, RecordMath.oneRepMax(weightKg: weight, reps: reps))
                }
                bestReps[set.exerciseID] = max(bestReps[set.exerciseID] ?? 0, reps)
            }
        }
        var result: [String: ExerciseRank] = [:]
        for id in Set(bestLoad.keys).union(bestReps.keys) {
            let info = index.info(id)
            let (ratio, best) = ratio(for: id, muscle: info.muscle, load: bestLoad[id], reps: bestReps[id], bodyweightKg: bodyweightKg)
            let tier = RankTier.tier(forRatio: ratio)
            result[id] = ExerciseRank(exerciseID: id, muscle: info.muscle, tier: tier, progress: progress(ratio, in: tier), best: best)
        }
        return result
    }

    static func muscleRanks(_ ranks: [String: ExerciseRank], index: ExerciseIndex) -> [MuscleRank] {
        MuscleGroup.allCases.map { muscle in
            let total = index.all.count { $0.muscle == muscle }
            let mine = ranks.values.filter { $0.muscle == muscle }
            guard !mine.isEmpty else { return MuscleRank(muscle: muscle, tier: nil, ranked: 0, total: total) }
            let average = Double(mine.reduce(0) { $0 + $1.tier.rawValue }) / Double(mine.count)
            return MuscleRank(muscle: muscle, tier: RankTier(rawValue: Int(average)) ?? .stone, ranked: mine.count, total: total)
        }
    }

    /// The overall rank once `placementCount` exercises are ranked: the average exercise tier.
    static func overall(_ ranks: [String: ExerciseRank]) -> RankTier? {
        guard ranks.count >= placementCount else { return nil }
        let average = Double(ranks.values.reduce(0) { $0 + $1.tier.rawValue }) / Double(ranks.count)
        return RankTier(rawValue: Int(average)) ?? .stone
    }

    /// The load (kg) whose estimated 1RM reaches `tier` for one exercise, for the rank ladder.
    static func loadNeeded(for tier: RankTier, exerciseID: String, muscle: MuscleGroup, bodyweightKg: Double) -> Double? {
        guard case .load(let multiple) = RankStandard.of(exerciseID, muscle: muscle) else { return nil }
        return tier.threshold * multiple * bodyweightKg
    }

    /// The calculator: the tier one lift would reach.
    static func tier(exerciseID: String, muscle: MuscleGroup, weightKg: Double, reps: Int, bodyweightKg: Double) -> RankTier {
        let load = weightKg > 0 ? RecordMath.oneRepMax(weightKg: weightKg, reps: reps) : nil
        return RankTier.tier(forRatio: ratio(for: exerciseID, muscle: muscle, load: load, reps: reps, bodyweightKg: bodyweightKg).0)
    }

    private static func ratio(for id: String, muscle: MuscleGroup, load: Double?, reps: Int?, bodyweightKg: Double) -> (Double, Double) {
        switch RankStandard.of(id, muscle: muscle) {
        case .load(let multiple):
            if let load, load > 0 {
                return (load / max(bodyweightKg * multiple, 1), load)
            }
            // Logged without weight: count reps against a generous body-weight standard.
            let best = Double(reps ?? 0)
            return (best / 30, best)
        case .reps(let target):
            let best = Double(reps ?? 0)
            return (best / Double(target), best)
        }
    }

    private static func progress(_ ratio: Double, in tier: RankTier) -> Double {
        guard let next = tier.next else { return 1 }
        return min(max((ratio - tier.threshold) / (next.threshold - tier.threshold), 0), 1)
    }
}
