import Foundation

/// Reminder copy and the choices offered in Settings. Edit freely; iOS allows 64 pending
/// notifications, and these options keep the count under 20.
enum ReminderConfig {
    static let firstTitle = "Good morning, start with a glass"
    static let title = "Time for some water"
    static let bodies = [
        "A glass now keeps today on track.",
        "Time for a sip. Your glass is waiting.",
        "Top up before the afternoon gets busy.",
        "A quick drink and you are a step closer to the goal.",
    ]

    /// The app's own explanation, shown before the system permission prompt. `count` is like
    /// "8 reminders a day" and `window` like "8:00 to 22:00".
    static let promptTitle = "A nudge through the day"
    static func promptMessage(count: String, window: String) -> String {
        "\(count), from \(window), each one a short line like the one above. Nothing else is sent. Change the times or turn reminders off in Settings at any time."
    }

    /// Shown when iOS is blocking notifications, with a button to the Settings app.
    static let deniedTitle = "Notifications are off"
    static var deniedMessage: String {
        "\(AppConfig.name) is not allowed to send notifications, so reminders cannot reach you. In the Settings app, open Notifications, turn on Allow Notifications, then come back."
    }
    /// The line under the reminder switch while it is on but iOS blocks notifications.
    static let blockedLine = "Notifications are off in the Settings app, so no reminders arrive."

    static let startHours = Array(5...12)
    static let endHours = Array(16...23)
    static let intervals: [ReminderInterval] = [
        ReminderInterval(minutes: 60, title: "Every hour"),
        ReminderInterval(minutes: 90, title: "Every 1.5 hours"),
        ReminderInterval(minutes: 120, title: "Every 2 hours"),
        ReminderInterval(minutes: 180, title: "Every 3 hours"),
    ]
}
