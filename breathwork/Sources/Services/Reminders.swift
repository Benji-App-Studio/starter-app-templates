import Foundation
import UserNotifications

/// Local notifications only. Nothing leaves the phone.
enum Reminders {
    private static let prefix = "ebbly.reminder."

    /// Asks once. Returns whether notifications are allowed.
    static func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral: return true
        case .denied: return false
        default: return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        }
    }

    /// Replaces every scheduled reminder with the ones that are on.
    static func schedule(_ reminders: [Reminder]) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard await requestPermission() else { return }
        for (index, reminder) in reminders.enumerated() where reminder.isOn {
            for weekday in reminder.weekdays {
                let content = UNMutableNotificationContent()
                content.title = "Time to breathe"
                content.body = "\(reminder.exerciseName): a few slow minutes."
                content.sound = .default
                var date = DateComponents()
                date.hour = reminder.hour
                date.minute = reminder.minute
                date.weekday = weekday
                let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
                let request = UNNotificationRequest(identifier: "\(prefix)\(index).\(weekday)", content: content, trigger: trigger)
                try? await center.add(request)
            }
        }
    }

    static func clearAll() async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
    }
}
