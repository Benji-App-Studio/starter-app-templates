import Foundation
import UserNotifications

/// The daily check-in reminder: a local notification, asked for only after the app's own pre-prompt.
enum ReminderScheduler {
    /// What the reminder depends on; `RootView` applies it again when any of it changes.
    struct Request: Hashable {
        let settings: ReminderSettings
        let name: String
        let isActive: Bool
    }

    private static let id = "daily-check-in"
    /// The last change. The next one waits for it, so quick changes cannot finish out of order.
    private static var work: Task<Void, Never>?

    /// Asks the system for permission. Returns whether reminders can be delivered.
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    /// True when the person turned notifications off; only iOS Settings can turn them back on.
    static func isDenied() async -> Bool {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .denied
    }

    static func apply(_ settings: ReminderSettings, name: String) async {
        let last = work
        let next = Task {
            await last?.value
            await schedule(settings, name: name)
        }
        work = next
        await next.value
    }

    private static func schedule(_ settings: ReminderSettings, name: String) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard settings.enabled else { return }
        let content = UNMutableNotificationContent()
        content.title = "How are you today, \(name)?"
        content.body = "Your daily check-in takes a minute."
        content.sound = .default
        let time = DateComponents(hour: settings.hour, minute: settings.minute)
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
