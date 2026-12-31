import Foundation
import UserNotifications

/// Local notifications only. What to plan is in `ReminderPlan`. iOS is asked for permission only when you
/// choose a reminder, never at launch.
enum Reminders {
    private static var center: UNUserNotificationCenter { .current() }

    static func currentPermission() async -> NotificationPermission {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: .granted
        case .denied: .needsSettings
        default: .notAsked
        }
    }

    /// Shows the system prompt if iOS can still ask; otherwise reports where things stand.
    static func requestPermission() async -> NotificationPermission {
        let current = await currentPermission()
        guard current == .notAsked else { return current }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        return granted ? .granted : .denied
    }

    /// Replaces everything that is planned. iOS keeps at most 64, so the daily ones go a month ahead,
    /// and the app plans again each time you open it.
    static func apply(_ plan: ReminderPlan) async {
        center.removeAllPendingNotificationRequests()
        guard await currentPermission() == .granted else { return }
        for reminder in plan.reminders(now: .now) {
            guard !Task.isCancelled else { return }
            let content = UNMutableNotificationContent()
            content.title = reminder.title
            content.body = reminder.body
            content.sound = .default
            let date = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: reminder.id, content: content, trigger: trigger))
        }
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }
}
