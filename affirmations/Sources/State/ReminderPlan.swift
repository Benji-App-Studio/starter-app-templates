import Foundation

/// How many reminders a day and between which times, in minutes from midnight.
struct ReminderPlan: Codable, Equatable {
    var isOn = false
    var count = 10
    var start = 9 * 60
    var end = 22 * 60

    static let countRange = 1...20

    /// Minutes the window lasts. An end at or before the start runs past midnight.
    var windowMinutes: Int {
        let span = end - start
        return span > 0 ? span : span + 24 * 60
    }
}
