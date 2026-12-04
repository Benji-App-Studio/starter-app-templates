import Foundation

/// Every reminder time between the first and the last, at the chosen interval, on the chosen days.
struct ReminderSchedule: Hashable {
    let start: Int
    let end: Int
    let interval: Int
    let days: Set<Int>
    let smart: Bool

    /// Minutes after midnight of each reminder in a day.
    var minutes: [Int] {
        guard interval > 0, end >= start else { return [] }
        return Array(stride(from: start, through: end, by: interval))
    }

    /// "From 8:00 AM until 10:00 PM".
    var windowText: String {
        "From \(Self.timeText(start)) until \(Self.timeText(end))"
    }

    var intervalText: String {
        Self.intervalText(interval)
    }

    static func intervalText(_ minutes: Int) -> String {
        let hours = minutes / 60
        let rest = minutes % 60
        switch (hours, rest) {
        case (0, _): return "\(rest) min"
        case (_, 0): return hours == 1 ? "1 hour" : "\(hours) hours"
        default: return "\(hours) h \(rest) min"
        }
    }

    static func timeText(_ minutes: Int) -> String {
        let date = Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }

    static func hourText(_ hour: Int) -> String { timeText(hour * 60) }
}
