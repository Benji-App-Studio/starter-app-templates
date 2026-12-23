import Foundation

/// One of the three reading reminders: the weekdays it rings on and the time.
nonisolated struct ReminderSlot: Codable, Hashable, Identifiable, Sendable {
    var id: Int
    var isOn = false
    /// Calendar weekdays, 1 (Sunday) to 7 (Saturday).
    var weekdays: Set<Int> = []
    var hour = 20
    var minute = 0

    var isSet: Bool { isOn && !weekdays.isEmpty }

    var time: Date {
        get { Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now }
        set {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            hour = parts.hour ?? 20
            minute = parts.minute ?? 0
        }
    }

    var timeText: String { time.formatted(date: .omitted, time: .shortened) }

    /// "Mon, Tue, Sat" in week order.
    var daysText: String {
        let symbols = Calendar.current.shortWeekdaySymbols
        return weekdays.sorted().map { symbols[$0 - 1] }.joined(separator: ", ")
    }

    static let empty: [ReminderSlot] = [ReminderSlot(id: 0), ReminderSlot(id: 1), ReminderSlot(id: 2)]
}
