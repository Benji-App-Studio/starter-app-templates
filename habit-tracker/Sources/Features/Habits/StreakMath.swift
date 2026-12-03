import Foundation

/// All streak and completion maths, computed on the fly from habits and their check-ins.
nonisolated enum StreakMath {
    /// The furthest back any loop looks, so a loop over days always ends.
    static let maxLookbackDays = 3650

    /// True when the habit is due on that day: a scheduled weekday on or after the day it was created.
    static func isScheduled(_ habit: HabitRecord, on date: Date) -> Bool {
        habit.days.contains(DayMath.weekday(date))
            && DayMath.daysBetween(habit.createdDay, date) >= 0
            && !habit.skipped.contains(DayMath.dayKey(date))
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

    /// Scheduled and met days between two dates, both inclusive, never past today.
    static func tally(_ habit: HabitRecord, from start: Date, to end: Date, today: Date) -> DaySummary {
        var summary = DaySummary()
        let last = min(DayMath.daysBetween(start, end), DayMath.daysBetween(start, today))
        guard last >= 0 else { return summary }
        for offset in 0...last {
            let date = DayMath.addDays(start, offset)
            guard isScheduled(habit, on: date) else { continue }
            summary.scheduled += 1
            summary.done += isDone(habit, on: date) ? 1 : 0
        }
        return summary
    }

    /// Met days between two dates, both inclusive, for the Group race and the Report.
    static func doneCount(_ habit: HabitRecord, from start: Date, to end: Date) -> Int {
        let span = DayMath.daysBetween(start, end)
        guard span >= 0 else { return 0 }
        return (0...span).filter { isDone(habit, on: DayMath.addDays(start, $0)) }.count
    }

    /// The most met days in any Monday-to-Sunday week since the habit began.
    static func bestWeek(_ habit: HabitRecord, today: Date) -> Int {
        let first = DayMath.monday(of: habit.createdDay)
        let weeks = min(DayMath.daysBetween(first, today) / 7, maxLookbackDays / 7)
        guard weeks >= 0 else { return 0 }
        return (0...weeks).map { index in
            let start = DayMath.addDays(first, index * 7)
            return doneCount(habit, from: start, to: DayMath.addDays(start, 6))
        }.max() ?? 0
    }

    /// Sum of logged values between two dates, both inclusive.
    static func volume(_ habit: HabitRecord, from start: Date, to end: Date) -> Int {
        let span = DayMath.daysBetween(start, end)
        guard span >= 0 else { return 0 }
        return (0...span).reduce(0) { $0 + (habit.values[DayMath.dayKey(DayMath.addDays(start, $1))] ?? 0) }
    }

    /// Days on which every scheduled habit was met, over all time.
    static func perfectDays(_ habits: [HabitRecord], today: Date) -> Int {
        guard let earliest = habits.map(\.createdDay).min() else { return 0 }
        let span = min(DayMath.daysBetween(earliest, today), maxLookbackDays)
        guard span >= 0 else { return 0 }
        return (0...span).filter { offset in
            let summary = daySummary(habits, on: DayMath.addDays(today, -offset))
            return summary.scheduled > 0 && summary.done == summary.scheduled
        }.count
    }

    /// The next day after today the habit is due, within a week.
    static func nextDue(_ habit: HabitRecord, after today: Date) -> Date? {
        (1...7).map { DayMath.addDays(today, $0) }.first { isScheduled(habit, on: $0) }
    }
}
