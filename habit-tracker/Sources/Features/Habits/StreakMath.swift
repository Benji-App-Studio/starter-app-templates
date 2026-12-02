import Foundation

/// All streak and completion maths, computed on the fly from habits and their check-ins.
nonisolated enum StreakMath {
    /// The furthest back any loop looks, so a loop over days always ends.
    static let maxLookbackDays = 3650

    /// True when the habit is due on that day: a scheduled weekday on or after the day it was created.
    static func isScheduled(_ habit: HabitRecord, on date: Date) -> Bool {
        habit.days.contains(DayMath.weekday(date)) && DayMath.daysBetween(habit.createdDay, date) >= 0
    }

    static func isDone(_ habit: HabitRecord, on date: Date) -> Bool {
        habit.done.contains(DayMath.dayKey(date))
    }

    static func stats(for habit: HabitRecord, today: Date) -> HabitStats {
        let span = min(DayMath.daysBetween(habit.createdDay, today), maxLookbackDays)
        guard span >= 0 else { return HabitStats(total: habit.done.count) }

        var stats = HabitStats(total: habit.done.count)
        for offset in 0...span {
            let date = DayMath.addDays(today, -offset)
            guard isScheduled(habit, on: date) else { continue }
            if isDone(habit, on: date) {
                stats.currentStreak += 1
            } else if offset > 0 {
                break
            }
        }

        var run = 0
        var scheduled30 = 0
        var done30 = 0
        for offset in stride(from: span, through: 0, by: -1) {
            let date = DayMath.addDays(today, -offset)
            guard isScheduled(habit, on: date) else { continue }
            let doneDay = isDone(habit, on: date)
            run = doneDay ? run + 1 : 0
            stats.bestStreak = max(stats.bestStreak, run)
            if offset < 30 {
                scheduled30 += 1
                done30 += doneDay ? 1 : 0
            }
        }
        stats.rate30 = scheduled30 == 0 ? 0 : Double(done30) / Double(scheduled30)
        return stats
    }

    static func daySummary(_ habits: [HabitRecord], on date: Date) -> DaySummary {
        var summary = DaySummary()
        for habit in habits where isScheduled(habit, on: date) {
            summary.scheduled += 1
            summary.done += isDone(habit, on: date) ? 1 : 0
        }
        return summary
    }

    /// Days in a row where every scheduled habit was done. Today only counts once it is complete.
    static func perfectDayStreak(_ habits: [HabitRecord], today: Date) -> Int {
        guard let earliest = habits.map(\.createdDay).min() else { return 0 }
        let span = min(DayMath.daysBetween(earliest, today), maxLookbackDays)
        guard span >= 0 else { return 0 }

        var streak = 0
        for offset in 0...span {
            let summary = daySummary(habits, on: DayMath.addDays(today, -offset))
            if summary.scheduled == 0 { continue }
            if summary.done == summary.scheduled {
                streak += 1
            } else if offset > 0 {
                break
            }
        }
        return streak
    }

    /// Completion per week for the last `weeks` weeks, oldest first, the current week last.
    static func weeklyRates(_ habits: [HabitRecord], today: Date, weeks: Int) -> [WeekRate] {
        let thisMonday = DayMath.monday(of: today)
        return (0..<weeks).map { index in
            let start = DayMath.addDays(thisMonday, -(weeks - 1 - index) * 7)
            var total = DaySummary()
            for offset in 0..<7 {
                let date = DayMath.addDays(start, offset)
                if DayMath.daysBetween(date, today) < 0 { break }
                let summary = daySummary(habits, on: date)
                total.scheduled += summary.scheduled
                total.done += summary.done
            }
            let rate = total.scheduled == 0 ? nil : Double(total.done) / Double(total.scheduled)
            return WeekRate(start: start, rate: rate)
        }
    }

    /// Completion across all habits over the last 30 days, 0…1.
    static func overallRate30(_ habits: [HabitRecord], today: Date) -> Double {
        var total = DaySummary()
        for offset in 0..<30 {
            let summary = daySummary(habits, on: DayMath.addDays(today, -offset))
            total.scheduled += summary.scheduled
            total.done += summary.done
        }
        return total.scheduled == 0 ? 0 : Double(total.done) / Double(total.scheduled)
    }

    /// The next day after today the habit is due, within a week.
    static func nextDue(_ habit: HabitRecord, after today: Date) -> Date? {
        (1...7).map { DayMath.addDays(today, $0) }.first { isScheduled(habit, on: $0) }
    }
}
