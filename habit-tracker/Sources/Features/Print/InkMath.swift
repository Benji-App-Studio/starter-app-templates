import Foundation

/// Turns logged days into ink. A full day is one day of ink, half a goal is half a day, and a sheet is
/// finished with `PrintSheet.length` days on it. Nothing here looks at streaks: a missed day takes no
/// ink away, it only adds none.
nonisolated enum InkMath {
    /// Small enough to forgive eight eighths that do not add up to one.
    private static let slack = 0.002

    /// The days of ink a habit has made up to and with `day`. Rounded, because the parts are added in
    /// any order and a difference in the last digit would look like new ink.
    static func total(_ habit: HabitRecord, through day: Day) -> Double {
        let sum = habit.share.reduce(0) { $1.key <= day ? $0 + $1.value : $0 }
        return (sum * 1000).rounded() / 1000
    }

    static func finished(_ total: Double) -> Int {
        Int((total + slack) / Double(PrintSheet.length))
    }

    /// Days of ink on the sheet that is on the press now.
    static func onPress(_ total: Double) -> Double {
        max(0, total - Double(finished(total) * PrintSheet.length))
    }

    /// The day each finished sheet got its last ink, first sheet first.
    static func finishDays(_ habit: HabitRecord) -> [Day] {
        var total = 0.0
        var days: [Day] = []
        for (day, share) in habit.share.sorted(by: { $0.key < $1.key }) {
            total += share
            while finished(total) > days.count { days.append(day) }
        }
        return days
    }

    /// The day a sheet would be finished when every due day from `start` on is done.
    static func finishDay(from start: Day, schedule: HabitSchedule, left: Double) -> Day? {
        guard !schedule.days.isEmpty else { return nil }
        var open = Int((left - slack).rounded(.up))
        var day = start
        while open > 0 {
            if schedule.isDue(day) { open -= 1 }
            if open > 0 { day = day + 1 }
        }
        return day
    }
}
