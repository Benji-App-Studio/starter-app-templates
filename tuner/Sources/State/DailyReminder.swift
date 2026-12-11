import Foundation

/// The daily practice reminder: on or off, and the time of day.
struct DailyReminder: Equatable, Sendable {
    var isOn = false
    var hour = 19
    var minute = 0

    var time: Date {
        get { Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? .now }
        set {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            hour = parts.hour ?? hour
            minute = parts.minute ?? minute
        }
    }
}
