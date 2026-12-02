import Foundation

/// Words for the alerts pre-prompt, shown before iOS asks for notification permission: what the app
/// sends and when, so the system prompt is never a surprise.
enum AlertsConfig {
    static let title = "Hear the dial run out"
    static let body = "\(AppConfig.name) can ring when the time is up, so you can turn the phone face down and stop checking it."
    /// What is sent and when. Keep this honest: the app sends nothing else.
    static let lines: [Benefit] = [
        Benefit(symbol: "timer", text: "One alert when a session ends"),
        Benefit(symbol: "cup.and.saucer", text: "One when a break is over"),
        Benefit(symbol: "bell.slash", text: "Nothing else: no reminders, no streak nudges"),
    ]
    static let allow = "Allow notifications"
    static let notNow = "Not now"

    /// When notifications were turned off before and only iOS Settings can turn them back on.
    static let offTitle = "Notifications are off"
    static let offBody = "You turned off notifications for \(AppConfig.name) earlier, so iOS will not ask again. Open Settings, tap Notifications and turn on Allow Notifications."
    static let openSettings = "Open Settings"
    /// Under the alerts switch in Settings while notifications are off in iOS.
    static let settingsNote = "Notifications are off for \(AppConfig.name) in iOS Settings, so the dial cannot ring."
}
