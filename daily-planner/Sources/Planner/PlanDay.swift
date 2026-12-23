import Foundation

/// Calendar math for planning days. A day is always the start of a calendar day.
nonisolated enum PlanDay {
    static var calendar: Calendar { Calendar.current }

    static func start(_ date: Date) -> Date { calendar.startOfDay(for: date) }

    static var today: Date { start(.now) }

    static func adding(_ days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: start(date)) ?? date
    }

    /// A stable key for completions: "2026-12-05".
    static func key(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    /// The seven days of the week holding `date`, starting on `firstWeekday` (1 Sunday, 2 Monday).
    static func week(containing date: Date, firstWeekday: Int) -> [Date] {
        let day = start(date)
        let weekday = calendar.component(.weekday, from: day)
        let back = (weekday - firstWeekday + 7) % 7
        let first = adding(-back, to: day)
        return (0..<7).map { adding($0, to: first) }
    }

    /// Every cell of a month grid: leading blanks are nil.
    static func monthGrid(for date: Date, firstWeekday: Int) -> [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: date) else { return [] }
        let first = interval.start
        let lead = (calendar.component(.weekday, from: first) - firstWeekday + 7) % 7
        let count = calendar.range(of: .day, in: .month, for: date)?.count ?? 30
        return Array(repeating: nil, count: lead) + (0..<count).map { Optional(adding($0, to: first)) }
    }

    /// Minutes since midnight of `date`.
    static func minuteOfDay(_ date: Date) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    /// The date of `minute` on planning day `day` (minutes past 1440 land on the next morning).
    static func date(day: Date, minute: Int) -> Date {
        calendar.date(byAdding: .minute, value: minute, to: start(day)) ?? day
    }

    /// The next quarter hour from now, as minutes of today.
    static var nextQuarter: Int {
        let now = minuteOfDay(.now)
        return min((now / 15 + 1) * 15, 23 * 60 + 45)
    }

    /// Short weekday symbols in display order.
    static func weekdaySymbols(firstWeekday: Int) -> [String] {
        let symbols = calendar.shortWeekdaySymbols
        return (0..<7).map { symbols[(firstWeekday - 1 + $0) % 7] }
    }
}
