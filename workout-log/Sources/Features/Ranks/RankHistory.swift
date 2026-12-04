import Foundation

/// Rank over time: the overall tier the logged workouts earned by the end of each recent week.
enum RankHistory {
    static func points(in workouts: [Workout], index: ExerciseIndex, bodyweightKg: Double,
                       weeks: Int = Theme.ranksHistoryWeeks, now: Date = .now) -> [RankHistoryPoint] {
        let thisWeek = DateMath.startOfWeek(now)
        return (0..<weeks).reversed().compactMap { back in
            let start = DateMath.adding(days: -7 * back, to: thisWeek)
            let end = DateMath.adding(days: 7, to: start)
            let upTo = workouts.filter { $0.finishedAt != nil && $0.startedAt < end }
            let ranks = RankMath.exerciseRanks(in: upTo, index: index, bodyweightKg: bodyweightKg)
            guard ranks.count >= RankMath.placementCount, let tier = RankMath.overall(ranks) else { return nil }
            return RankHistoryPoint(weekStart: start, tier: tier)
        }
    }
}
