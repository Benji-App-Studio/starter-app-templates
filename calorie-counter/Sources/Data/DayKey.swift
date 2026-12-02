import Foundation

/// Calendar days stored as local `yyyymmdd` integers: ordered, easy to query, and a late snack stays
/// on the day it was eaten whatever the time zone does later.
enum DayKey {
    static func key(for date: Date, calendar: Calendar = .current) -> Int {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return (parts.year ?? 0) * 10_000 + (parts.month ?? 0) * 100 + (parts.day ?? 0)
    }

    static var today: Int { key(for: .now) }

    /// Local midnight of the day.
    static func date(for key: Int, calendar: Calendar = .current) -> Date {
        let parts = DateComponents(year: key / 10_000, month: key / 100 % 100, day: key % 100)
        return calendar.date(from: parts) ?? .now
    }

    static func shift(_ key: Int, by days: Int, calendar: Calendar = .current) -> Int {
        let moved = calendar.date(byAdding: .day, value: days, to: date(for: key)) ?? date(for: key)
        return self.key(for: moved)
    }

    /// Monday to Sunday of the week that contains `key`.
    static func week(of key: Int, calendar: Calendar = .current) -> [Int] {
        let weekday = calendar.component(.weekday, from: date(for: key))
        let offsetFromMonday = (weekday + 5) % 7
        let monday = shift(key, by: -offsetFromMonday)
        return (0..<7).map { shift(monday, by: $0) }
    }

    static func dayOfMonth(_ key: Int) -> Int { key % 100 }

    /// "Today", "Yesterday", or a date: "Mon, Nov 24" (short) or "Monday, November 24" (long).
    static func title(for key: Int, long: Bool = false) -> String {
        let today = Self.today
        if key == today { return "Today" }
        if key == shift(today, by: -1) { return "Yesterday" }
        let date = date(for: key)
        return long
            ? date.formatted(.dateTime.weekday(.wide).month(.wide).day())
            : date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }
}
