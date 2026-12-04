import Foundation

/// The daily check-in reminder. Off until the person says yes to the app's own pre-prompt.
nonisolated struct ReminderSettings: Codable, Equatable, Sendable {
    var enabled = false
    var hour = 9
    var minute = 0

    func date(on day: Date = .now, calendar: Calendar = .current) -> Date {
        calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }
}
