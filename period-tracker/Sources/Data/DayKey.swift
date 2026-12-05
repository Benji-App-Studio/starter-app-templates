import Foundation

/// Day arithmetic in the current calendar. Days are compared by calendar components, never by
/// seconds, so daylight-saving changes never shift a period by a day.
nonisolated enum DayKey {
    static var calendar: Calendar { .current }

    static func of(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    /// Whole days from `start` to `end` (negative when `end` is earlier).
    static func days(from start: Date, to end: Date) -> Int {
        calendar.dateComponents([.day], from: of(start), to: of(end)).day ?? 0
    }

    static func add(_ days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: of(date)) ?? date
    }

    static func isSameDay(_ a: Date, _ b: Date) -> Bool {
        calendar.isDate(a, inSameDayAs: b)
    }

    /// The first day of the month that contains `date`.
    static func monthStart(_ date: Date) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? of(date)
    }

    static func addMonths(_ months: Int, to date: Date) -> Date {
        calendar.date(byAdding: .month, value: months, to: monthStart(date)) ?? date
    }

    /// The month's days, padded at the front with nils so the first day sits under its weekday.
    static func grid(for month: Date) -> [Date?] {
        let start = monthStart(month)
        let count = calendar.range(of: .day, in: .month, for: start)?.count ?? 30
        let weekday = calendar.component(.weekday, from: start)
        let leading = (weekday - calendar.firstWeekday + 7) % 7
        return Array(repeating: nil, count: leading) + (0..<count).map { add($0, to: start) }
    }

    /// Very short weekday symbols in the calendar's week order.
    static var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }
}
