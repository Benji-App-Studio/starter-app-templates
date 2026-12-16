import Foundation

/// XP, levels and the streak, all derived from finished workouts (plus XP from claimed quests).
enum ProgressMath {
    /// XP a finished workout earns: a base, a little per completed set and a bonus per record.
    static func xp(for workout: Workout) -> Int {
        guard workout.finishedAt != nil else { return 0 }
        return 50 + 10 * workout.completedSets.count + 25 * workout.recordCount
    }

    /// Where a workout's XP came from, for the breakdown after Finish. Sums to `xp(for:)`.
    static func xpParts(for workout: Workout) -> [(label: String, xp: Int)] {
        guard workout.finishedAt != nil else { return [] }
        var parts = [("Workout", 50), ("Sets", 10 * workout.completedSets.count)]
        if workout.recordCount > 0 { parts.append(("Records", 25 * workout.recordCount)) }
        return parts
    }

    static func totalXP(_ workouts: [Workout], bonus: Int) -> Int {
        workouts.reduce(bonus) { $0 + xp(for: $1) }
    }

    /// Level n needs 150·n XP to reach n + 1. Level 1 starts at 0.
    static func level(forXP xp: Int) -> Int {
        var level = 1
        var floor = 0
        while xp >= floor + xpToNext(level) {
            floor += xpToNext(level)
            level += 1
        }
        return level
    }

    static func xpToNext(_ level: Int) -> Int { 150 * level }

    /// 0…1 through the current level.
    static func levelProgress(forXP xp: Int) -> Double {
        let level = level(forXP: xp)
        let floor = (1..<level).reduce(0) { $0 + xpToNext($1) }
        return Double(xp - floor) / Double(xpToNext(level))
    }

    /// Days in the current streak. A streak counts days from the first workout of a run to today and
    /// breaks after more than `allowedRest` rest days in a row.
    static let allowedRest = 2

    static func streakDays(_ workouts: [Workout], now: Date = .now, calendar: Calendar = .current) -> Int {
        let days = Set(workouts.filter { $0.finishedAt != nil }.map { calendar.startOfDay(for: $0.startedAt) })
        guard let latest = days.max() else { return 0 }
        let today = calendar.startOfDay(for: now)
        let sinceLatest = calendar.dateComponents([.day], from: latest, to: today).day ?? 0
        guard sinceLatest <= allowedRest else { return 0 }
        var start = latest
        var cursor = latest
        while true {
            let earlier = days.filter { $0 < cursor }.max()
            guard let earlier, (calendar.dateComponents([.day], from: earlier, to: cursor).day ?? 0) <= allowedRest + 1 else { break }
            start = earlier
            cursor = earlier
        }
        return (calendar.dateComponents([.day], from: start, to: today).day ?? 0) + 1
    }

    /// Workout days in the last seven days, oldest first, for the profile's week strip.
    static func lastSevenDays(_ workouts: [Workout], now: Date = .now, calendar: Calendar = .current) -> [(day: Date, trained: Bool)] {
        let days = Set(workouts.filter { $0.finishedAt != nil }.map { calendar.startOfDay(for: $0.startedAt) })
        let today = calendar.startOfDay(for: now)
        return (0..<7).reversed().compactMap { offset in
            calendar.date(byAdding: .day, value: -offset, to: today).map { ($0, days.contains($0)) }
        }
    }
}
