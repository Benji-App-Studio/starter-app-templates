import Foundation

/// Calendar days as local `yyyy-MM-dd` strings, built from calendar components so they sort as text
/// and never shift with time zones.
enum DayKey {
    static func key(for date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return key(year: parts.year ?? 2000, month: parts.month ?? 1, day: parts.day ?? 1)
    }

    /// `month` is 1–12.
    static func key(year: Int, month: Int, day: Int) -> String {
        let y = String(year)
        let m = month < 10 ? "0\(month)" : String(month)
        let d = day < 10 ? "0\(day)" : String(day)
        return "\(y)-\(m)-\(d)"
    }

    static var today: String { key(for: .now) }

    static func date(from key: String, calendar: Calendar = .current) -> Date {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return .now }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])) ?? .now
    }

    static func adding(_ days: Int, to key: String, calendar: Calendar = .current) -> String {
        let date = calendar.date(byAdding: .day, value: days, to: Self.date(from: key)) ?? .now
        return Self.key(for: date)
    }

    static func year(of key: String) -> Int {
        Int(key.prefix(4)) ?? Calendar.current.component(.year, from: .now)
    }

    /// `month` is 1–12.
    static func daysInMonth(year: Int, month: Int, calendar: Calendar = .current) -> Int {
        guard let date = calendar.date(from: DateComponents(year: year, month: month)),
              let range = calendar.range(of: .day, in: .month, for: date) else { return 30 }
        return range.count
    }

    /// "Thursday, November 27"
    static func long(_ key: String) -> String {
        date(from: key).formatted(.dateTime.weekday(.wide).month(.wide).day())
    }

    /// "Nov 27"
    static func short(_ key: String) -> String {
        date(from: key).formatted(.dateTime.month(.abbreviated).day())
    }

    /// "Thu"
    static func weekday(_ key: String) -> String {
        date(from: key).formatted(.dateTime.weekday(.abbreviated))
    }

    /// "T"
    static func weekdayInitial(_ key: String) -> String {
        date(from: key).formatted(.dateTime.weekday(.narrow))
    }

    /// "Today", "Yesterday" or the long date.
    static func relative(_ key: String) -> String {
        if key == today { return "Today" }
        if key == adding(-1, to: today) { return "Yesterday" }
        return long(key)
    }

    /// The day of the month, 1–31.
    static func dayOfMonth(_ key: String) -> Int {
        Int(key.suffix(2)) ?? 1
    }

    /// A number that is the same for a day every time, so its watercolour dab keeps its shape.
    static func seed(_ key: String) -> Int {
        key.split(separator: "-").compactMap { Int($0) }.reduce(0) { $0 * 37 + $1 }
    }

    /// "November" for a `yyyy-MM` month.
    static func monthName(_ month: String) -> String {
        date(from: "\(month)-01").formatted(.dateTime.month(.wide))
    }

    /// The seven days of the week that holds `key`, starting on the calendar's first weekday.
    static func week(of key: String, calendar: Calendar = .current) -> [String] {
        let weekday = calendar.component(.weekday, from: date(from: key, calendar: calendar))
        let offset = (weekday - calendar.firstWeekday + 7) % 7
        let start = adding(-offset, to: key, calendar: calendar)
        return (0..<7).map { adding($0, to: start, calendar: calendar) }
    }

    /// "8:00 PM" for an hour of the day.
    static func hour(_ hour: Int) -> String {
        let date = Calendar.current.date(from: DateComponents(year: 2000, month: 1, day: 1, hour: hour)) ?? .now
        return date.formatted(.dateTime.hour().minute())
    }
}
