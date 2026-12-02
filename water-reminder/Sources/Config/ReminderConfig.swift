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

    static let startHours = Array(5...12)
    static let endHours = Array(16...23)
    static let intervals: [ReminderInterval] = [
        ReminderInterval(minutes: 60, title: "Every hour"),
        ReminderInterval(minutes: 90, title: "Every 1.5 hours"),
        ReminderInterval(minutes: 120, title: "Every 2 hours"),
        ReminderInterval(minutes: 180, title: "Every 3 hours"),
    ]
}
