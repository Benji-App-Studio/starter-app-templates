import Foundation

/// One day of the week: the hours fasted, the goal those fasts aimed for, and whether one of them
/// reached its own goal. Drawn as a bar in History and as a moon above the timer.
struct DayHours: Identifiable, Equatable {
    /// Start of the day.
    let date: Date
    let label: String
    let hours: Double
    /// The largest goal among the day's fasts; 0 when there was no fast.
    let goalHours: Int
    /// A fast that ended this day reached its own goal, or the running fast has reached it.
    let reached: Bool
    /// The running fast counts on this day (today only).
    let isRunning: Bool
    let isToday: Bool

    var id: Date { date }

    var moon: MoonKind {
        if reached { return .reached }
        guard hours > 0, goalHours > 0 else { return .none }
        let share = hours / Double(goalHours)
        return isRunning ? .running(share) : .partial(share)
    }

    /// The last seven days. A fast counts on the day it ended; the running one counts today.
    /// Each fast is held to its own goal, as the streak is.
    static func week(fasts: [Fast], active: Fast?, now: Date, calendar: Calendar = .current) -> [DayHours] {
        let today = FastCalendar.dayNumber(now)
        var hoursByDay: [Int: Double] = [:]
        var goalByDay: [Int: Int] = [:]
        var reachedDays: Set<Int> = []
        for fast in fasts {
            guard let endedAt = fast.endedAt else { continue }
            let day = FastCalendar.dayNumber(endedAt)
            hoursByDay[day, default: 0] += fast.duration(at: now) / 3600
            goalByDay[day] = max(goalByDay[day] ?? 0, fast.goalHours)
            if fast.isGoalReached(at: now) { reachedDays.insert(day) }
        }
        if let active {
            hoursByDay[today, default: 0] += active.duration(at: now) / 3600
            goalByDay[today] = max(goalByDay[today] ?? 0, active.goalHours)
            if active.isGoalReached(at: now) { reachedDays.insert(today) }
        }

        return (0..<7).map { index in
            let date = calendar.startOfDay(for: calendar.date(byAdding: .day, value: index - 6, to: now) ?? now)
            let day = FastCalendar.dayNumber(date)
            return DayHours(
                date: date,
                label: FastFormat.weekday(date),
                hours: hoursByDay[day] ?? 0,
                goalHours: goalByDay[day] ?? 0,
                reached: reachedDays.contains(day),
                isRunning: day == today && active != nil,
                isToday: day == today
            )
        }
    }

    /// True for the oldest day of `days`, where a row of days starts without a gap.
    func isFirst(in days: [DayHours]) -> Bool {
        days.first?.id == id
    }

    /// What VoiceOver says for the day: "Mon, 16h 24m, goal reached", "Tue, 13h 12m of 16h",
    /// "Wed, no fast".
    var spoken: String {
        let name = isToday ? "Today" : label
        if reached { return "\(name), \(FastFormat.duration(hours * 3600)), goal reached" }
        guard hours > 0 else { return "\(name), no fast" }
        return "\(name), \(FastFormat.duration(hours * 3600)) of \(goalHours)h"
    }
}
