import Foundation

/// Whether a repeating event falls on a given day.
enum EventSchedule {
    static func occurs(_ event: CareEvent, on day: Date) -> Bool {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: event.date)
        let target = calendar.startOfDay(for: day)
        guard target >= start else { return false }
        switch EventRepeat(rawValue: event.repeats) ?? .none {
        case .none: return target == start
        case .daily: return true
        case .weekly: return calendar.component(.weekday, from: start) == calendar.component(.weekday, from: target)
        case .monthly: return falls(start, on: target)
        case .yearly: return calendar.component(.month, from: start) == calendar.component(.month, from: target) && falls(start, on: target)
        }
    }

    /// The same day of the month; the 29th to the 31st come on the last day of a shorter month.
    private static func falls(_ start: Date, on target: Date) -> Bool {
        let calendar = Calendar.current
        let last = calendar.range(of: .day, in: .month, for: target)?.count ?? 31
        return calendar.component(.day, from: target) == min(calendar.component(.day, from: start), last)
    }

    /// The event's time on `day`.
    static func time(of event: CareEvent, on day: Date) -> Date {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: event.date)
        return Calendar.current.date(bySettingHour: parts.hour ?? 9, minute: parts.minute ?? 0, second: 0, of: day) ?? day
    }
}
