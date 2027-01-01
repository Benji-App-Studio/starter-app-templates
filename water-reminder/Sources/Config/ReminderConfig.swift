import Foundation

/// Reminder copy and the choices offered on the Reminders screen.
enum ReminderConfig {
    /// For a first reminder before 11 in the morning.
    static let firstTitle = "Good morning"
    static let firstBody = "A glass now is the easiest one of the day."
    static let title = "Time for a glass"
    static let bodies = [
        "Your glass has room for more.",
        "A glass now keeps the day on time.",
        "Two minutes, one glass.",
        "Someone is waiting for the water to rise.",
    ]
    static let logAction = "Log a glass"
    static let trialTitle = "Your free trial ends in 2 days"
    static let trialBody = "Nothing to do if you want to keep Pro. To cancel, open your App Store subscriptions."
    static let deniedTitle = "Notifications are off"
    static var deniedMessage: String {
        "\(AppConfig.name) is not allowed to send notifications. In the Settings app, open Notifications, turn on Allow Notifications, then come back."
    }
    static let intervals = [30, 45, 60, 90, 120, 150, 180, 240]
}
