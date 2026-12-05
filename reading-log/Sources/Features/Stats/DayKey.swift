import Foundation

/// Days are counted from local midnight to midnight. Every per-day lookup (streaks, goals,
/// charts, the calendar) uses this number.
nonisolated enum DayKey {
    static func number(for date: Date, calendar: Calendar = .current) -> Int {
        let origin = calendar.startOfDay(for: Date(timeIntervalSinceReferenceDate: 0))
        return calendar.dateComponents([.day], from: origin, to: calendar.startOfDay(for: date)).day ?? 0
    }

    static var today: Int { number(for: .now) }

    /// The start of the day `offset` days from today (negative is the past).
    static func date(daysFromToday offset: Int, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: .now)) ?? .now
    }
}
