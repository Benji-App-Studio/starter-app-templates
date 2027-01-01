import Foundation

/// Local calendar days as `YYYY-MM-DD`, the key drinks are grouped by.
enum DayKey {
    private static var calendar: Calendar { .current }

    static func key(for date: Date = .now) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(parts.year ?? 0)-\(padded(parts.month ?? 1))-\(padded(parts.day ?? 1))"
    }

    /// Midnight at the start of `key`, or today when the key cannot be read.
    static func date(for key: String) -> Date {
        let numbers = key.split(separator: "-").compactMap { Int($0) }
        guard numbers.count == 3 else { return calendar.startOfDay(for: .now) }
        let parts = DateComponents(year: numbers[0], month: numbers[1], day: numbers[2])
        return calendar.date(from: parts) ?? calendar.startOfDay(for: .now)
    }

    /// The clock time of `moment`, on the day `key`.
    static func time(_ moment: Date, on key: String) -> Date {
        let parts = calendar.dateComponents([.hour, .minute], from: moment)
        return calendar.date(bySettingHour: parts.hour ?? 12, minute: parts.minute ?? 0, second: 0, of: date(for: key)) ?? date(for: key)
    }

    static func adding(_ days: Int, to key: String) -> String {
        let date = calendar.date(byAdding: .day, value: days, to: date(for: key)) ?? .now
        return self.key(for: date)
    }

    /// The last `count` days ending with `today`, oldest first.
    static func recent(_ count: Int, endingOn today: String = key()) -> [String] {
        (0..<count).map { adding($0 - (count - 1), to: today) }
    }

    private static func padded(_ value: Int) -> String {
        value < 10 ? "0\(value)" : "\(value)"
    }
}
