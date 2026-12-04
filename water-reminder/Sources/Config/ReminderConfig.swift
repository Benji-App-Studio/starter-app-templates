import Foundation

/// Reminder copy and the choices offered on the Reminders screen.
enum ReminderConfig {
    static let firstTitle = "Good morning! Start with a glass"
    static let title = "Time for a sip"
    static let bodies = [
        "Your character is getting thirsty.",
        "A glass now keeps today on track.",
        "Top up before the afternoon gets busy.",
        "A quick drink and you are closer to your goal.",
        "Water break! Your future self says thanks.",
    ]
    /// The example notification on the onboarding warm-up.
    static let trialTitle = "Your free trial ends in 2 days"
    static let trialBody = "Nothing to do if you want to keep Pro. To cancel, open your App Store subscriptions."
    static let sampleTitle = "Water lifts your mood"
    static let deniedTitle = "Notifications are off"
    static var deniedMessage: String {
        "\(AppConfig.name) is not allowed to send notifications. In the Settings app, open Notifications, turn on Allow Notifications, then come back."
    }
    static let intervals = [30, 45, 60, 90, 120, 150, 180, 240]
}
