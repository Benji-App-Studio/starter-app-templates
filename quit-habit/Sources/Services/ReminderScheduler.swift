import Foundation
import UserNotifications

/// The daily check-in reminder: a local notification, asked for only after the app's own pre-prompt.
enum ReminderScheduler {
    private static let id = "daily-check-in"

    /// Asks the system for permission. Returns whether reminders can be delivered.
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    static func apply(_ settings: ReminderSettings, name: String) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard settings.enabled else { return }
        let content = UNMutableNotificationContent()
        content.title = "How are you today, \(name)?"
        content.body = "Your daily check-in takes a minute."
        content.sound = .default
        var components = DateComponents()
        components.hour = settings.hour
        components.minute = settings.minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
