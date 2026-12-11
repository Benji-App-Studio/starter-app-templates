import Foundation

/// Totals and streaks worked out from sessions.
struct Stats {
    let sessions: [BreathSession]
    var calendar = Calendar.current

    var totalBreaths: Int { sessions.reduce(0) { $0 + $1.breaths } }
    var totalMinutes: Int { (sessions.reduce(0) { $0 + $1.seconds } + 30) / 60 }

    var practiceDays: Set<Date> {
        Set(sessions.map { calendar.startOfDay(for: $0.date) })
    }

    /// Days in a row with a session, ending today, or yesterday if today has none yet.
    func streak(today: Date = .now) -> Int {
        let days = practiceDays
        var day = calendar.startOfDay(for: today)
        if !days.contains(day) {
            day = calendar.date(byAdding: .day, value: -1, to: day) ?? day
        }
        var count = 0
        while days.contains(day) {
            count += 1
            day = calendar.date(byAdding: .day, value: -1, to: day) ?? day
        }
        return count
    }

    func practiced(on date: Date) -> Bool {
        practiceDays.contains(calendar.startOfDay(for: date))
    }

    /// Minutes in the current week (Sunday or Monday start, as the calendar says).
    func minutesThisWeek(now: Date = .now) -> Int {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: now) else { return 0 }
        return (sessions.filter { week.contains($0.date) }.reduce(0) { $0 + $1.seconds } + 30) / 60
    }

    /// The seven days of the current week, for the home strip.
    func weekDays(now: Date = .now) -> [Date] {
        guard let start = calendar.dateInterval(of: .weekOfYear, for: now)?.start else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }
}
