import Foundation

/// Totals and days in a row, worked out from the sessions.
struct Stats {
    let sessions: [BreathSession]
    var calendar = Calendar.current

    var breaths: Int { sessions.reduce(0) { $0 + $1.breaths } }
    var minutes: Int { (sessions.reduce(0) { $0 + $1.seconds } + 30) / 60 }

    /// Days in a row with a session, up to today, or up to yesterday while today has none yet.
    func streak(today: Date = .now) -> Int {
        let days = Set(sessions.map { calendar.startOfDay(for: $0.date) })
        func before(_ day: Date) -> Date {
            // Where the clock changes at midnight, a day can start at one o'clock.
            calendar.startOfDay(for: calendar.date(byAdding: .day, value: -1, to: day) ?? .distantPast)
        }
        var day = calendar.startOfDay(for: today)
        if !days.contains(day) { day = before(day) }
        var count = 0
        while days.contains(day) {
            count += 1
            day = before(day)
        }
        return count
    }
}
