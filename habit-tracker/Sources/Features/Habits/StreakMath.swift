import Foundation

/// All streak and count maths, worked out on the fly from habits and their logs.
nonisolated enum StreakMath {
    /// The furthest back any loop looks, so a loop over days always ends.
    static let maxLookbackDays = 3650

    private static func span(from first: Day, to today: Day) -> Int {
        min(today - first, maxLookbackDays)
    }

    static func stats(for habit: HabitRecord, today: Day) -> HabitStats {
        var stats = HabitStats(total: habit.done.count)
        let span = span(from: habit.created, to: today)
        guard span >= 0 else { return stats }

        var run = 0
        var (due30, done30) = (0, 0)
        for day in (today.number - span...today.number).map(Day.init(number:)) where habit.isDue(day) {
            let done = habit.isDone(day)
            // Today is not over: it can make a run longer, but it cannot end one.
            if done { run += 1 } else if day < today { run = 0 }
            stats.bestStreak = max(stats.bestStreak, run)
            if today - day < 30, done || day < today {
                due30 += 1
                done30 += done ? 1 : 0
            }
        }
        stats.currentStreak = run
        stats.rate30 = due30 == 0 ? 0 : Double(done30) / Double(due30)
        return stats
    }

    static func summary(_ habits: [HabitRecord], on day: Day) -> DaySummary {
        var summary = DaySummary()
        for habit in habits where habit.isDue(day) {
            summary.due += 1
            summary.done += habit.isDone(day) ? 1 : 0
        }
        return summary
    }

    /// Due and done days between two days, both inclusive, never past today. Today is not over, so it
    /// counts once it is done.
    static func tally(_ habit: HabitRecord, from start: Day, to end: Day, today: Day) -> DaySummary {
        var summary = DaySummary()
        let last = min(end, today)
        guard last >= start else { return summary }
        for day in (start.number...last.number).map(Day.init(number:)) where habit.isDue(day) {
            let done = habit.isDone(day)
            guard done || day < today else { continue }
            summary.due += 1
            summary.done += done ? 1 : 0
        }
        return summary
    }

    /// How much was done in each of the last `weeks` weeks, oldest first, this week last.
    static func weeks(_ habits: [HabitRecord], today: Day, count: Int) -> [WeekRate] {
        (0..<count).map { index in
            let start = today.startOfWeek - (count - 1 - index) * 7
            let total = habits.reduce(into: DaySummary()) { sum, habit in
                let part = tally(habit, from: start, to: start + 6, today: today)
                sum.due += part.due
                sum.done += part.done
            }
            return WeekRate(start: start, rate: total.due == 0 ? nil : Double(total.done) / Double(total.due))
        }
    }

    /// Done days between two days, both inclusive.
    static func doneCount(_ habit: HabitRecord, from start: Day, to end: Day) -> Int {
        habit.done.count { $0 >= start && $0 <= end }
    }

    /// The most done days in any week so far, this one not counted.
    static func bestWeek(_ habit: HabitRecord, today: Day) -> Int {
        let current = today.startOfWeek
        return Dictionary(grouping: habit.done.filter { $0 < current }, by: \.startOfWeek).values.map(\.count).max() ?? 0
    }

    /// Days on which every due habit was done.
    static func fullDays(_ habits: [HabitRecord], today: Day) -> Int {
        guard let first = habits.map(\.created).min() else { return 0 }
        let span = span(from: first, to: today)
        guard span >= 0 else { return 0 }
        return (0...span).count { offset in
            let summary = summary(habits, on: today - offset)
            return summary.due > 0 && summary.done == summary.due
        }
    }
}
