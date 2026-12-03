import Foundation

/// Calendar helpers. Days are local calendar days keyed as "YYYY-MM-DD"; weekdays are
/// 0 = Sunday … 6 = Saturday, the same numbering the habits store.
nonisolated enum DayMath {
    static var calendar: Calendar { .current }

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static func addDays(_ date: Date, _ days: Int) -> Date {
        calendar.date(byAdding: .day, value: days, to: startOfDay(date)) ?? date
    }

    static func dayKey(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let year = parts.year ?? 0
        let month = parts.month ?? 0
        let day = parts.day ?? 0
        return "\(year)-\(month < 10 ? "0" : "")\(month)-\(day < 10 ? "0" : "")\(day)"
    }

    /// The start of the day a "YYYY-MM-DD" key names, or nil for a malformed key.
    static func date(fromKey key: String) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }

    /// Whole days from `from` to `to` (negative when `to` is earlier).
    static func daysBetween(_ from: Date, _ to: Date) -> Int {
        calendar.dateComponents([.day], from: startOfDay(from), to: startOfDay(to)).day ?? 0
    }

    /// 0 = Sunday … 6 = Saturday.
    static func weekday(_ date: Date) -> Int {
        calendar.component(.weekday, from: date) - 1
    }

    /// The Monday that starts the week containing `date`.
    static func monday(of date: Date) -> Date {
        addDays(date, -((weekday(date) + 6) % 7))
    }
}
