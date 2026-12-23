import Foundation

/// Words for notification permission states in Settings.
enum NotificationsConfig {
    static let openSettings = "Open Settings"
    static let settingsNote = "Notifications are off for \(AppConfig.name) in iOS Settings, so reminders cannot arrive."
}
