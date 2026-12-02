import Foundation

/// Hours fasted on one day of the week chart.
struct DayHours: Identifiable, Equatable {
    /// Start of the day.
    let date: Date
    let label: String
    let hours: Double
    let isToday: Bool

    var id: Date { date }

    /// The last seven days. A fast counts on the day it ended; the running one counts today.
    static func week(fasts: [Fast], active: Fast?, now: Date, calendar: Calendar = .current) -> [DayHours] {
        let today = FastCalendar.dayNumber(now)
        var hoursByDay: [Int: Double] = [:]
        for fast in fasts {
            guard let endedAt = fast.endedAt else { continue }
            hoursByDay[FastCalendar.dayNumber(endedAt), default: 0] += fast.duration(at: now) / 3600
        }
        if let active {
            hoursByDay[today, default: 0] += active.duration(at: now) / 3600
        }

        return (0..<7).map { index in
            let date = calendar.startOfDay(for: calendar.date(byAdding: .day, value: index - 6, to: now) ?? now)
            let day = FastCalendar.dayNumber(date)
            return DayHours(date: date, label: FastFormat.weekday(date), hours: hoursByDay[day] ?? 0, isToday: day == today)
        }
    }
}
