import Foundation

/// Calendar days stored as local `yyyymmdd` integers: ordered, easy to query, and a late snack stays
/// on the day it was eaten whatever the time zone does later.
enum DayKey {
    static func key(for date: Date, calendar: Calendar = .days) -> Int {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return (parts.year ?? 0) * 10_000 + (parts.month ?? 0) * 100 + (parts.day ?? 0)
    }

    /// Local midnight of the day.
    static func date(for key: Int, calendar: Calendar = .days) -> Date {
        let parts = DateComponents(year: key / 10_000, month: key / 100 % 100, day: key % 100)
        return calendar.date(from: parts) ?? .now
    }

    static func shift(_ key: Int, by days: Int, calendar: Calendar = .days) -> Int {
        let start = date(for: key, calendar: calendar)
        return self.key(for: calendar.date(byAdding: .day, value: days, to: start) ?? start, calendar: calendar)
    }

    /// The seven days of the week that contains `key`, from the first weekday of the calendar.
    static func week(of key: Int, calendar: Calendar = .days) -> [Int] {
        let weekday = calendar.component(.weekday, from: date(for: key, calendar: calendar))
        let first = shift(key, by: -((weekday - calendar.firstWeekday + 7) % 7), calendar: calendar)
        return (0..<7).map { shift(first, by: $0, calendar: calendar) }
    }

    /// "Today", "Yesterday" or "Mon, Nov 24". `today` comes from the app's clock, so it is right after midnight.
    static func title(for key: Int, today: Int) -> String {
        if key == today { return "Today" }
        if key == shift(today, by: -1) { return "Yesterday" }
        return date(for: key).formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }
}

extension Calendar {
    /// The Gregorian calendar with the person's time zone and first weekday. A phone set to another calendar
    /// counts the years differently, and the saved days must not depend on that.
    static var days: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        calendar.firstWeekday = Calendar.current.firstWeekday
        return calendar
    }
}
