import Foundation

/// Words for the notification pre-prompt, shown before iOS asks for permission: what the app
/// sends and when, so the system prompt is never a surprise. Keep the lines honest: the app sends
/// nothing beyond these two notifications.
enum NotificationsConfig {
    static let goalTitle = "An alert at your goal"
    static func goalBody(hours: Int) -> String {
        "\(AppConfig.name) can tell you the moment your \(hours)-hour fast is done, so you can put the phone away instead of checking the ring."
    }

    static let startTitle = "A nudge to start"
    static func startBody(time: String) -> String {
        "\(AppConfig.name) can remind you at \(time) each day, when your last meal is usually over."
    }

    /// What is sent and when. `{time}` becomes the usual start time.
    static let lines: [Benefit] = [
        Benefit(symbol: "bell", text: "One alert when a fast reaches its goal, if you turn it on"),
        Benefit(symbol: "clock", text: "One reminder a day at {time}, if you turn it on"),
        Benefit(symbol: "bell.slash", text: "Nothing else: no streak nudges, no offers"),
    ]

    static let allow = "Allow notifications"
    static let notNow = "Not now"

    /// When notifications were turned off before and only iOS Settings can turn them back on.
    static let offTitle = "Notifications are off"
    static let offBody = "You turned off notifications for \(AppConfig.name) earlier, so iOS will not ask again. Open Settings, tap Notifications and turn on Allow Notifications."
    static let openSettings = "Open Settings"
    /// Under the reminder switches in Settings while notifications are off in iOS.
    static let settingsNote = "Notifications are off for \(AppConfig.name) in iOS Settings, so these cannot arrive."
}
