import Foundation
import UserNotifications

/// Daily local notifications between the first and last reminder. The system permission prompt is
/// shown only from `ReminderPromptSheet`'s "Allow notifications" button, after the app's own
/// explanation; never at launch and never straight from a switch.
enum Reminders {
    private static var center: UNUserNotificationCenter { .current() }
    private static let prefix = "water.reminder."

    /// Reads the current permission without asking for it.
    static func access() async -> NotificationAccess {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: .allowed
        case .denied: .denied
        default: .notAsked
        }
    }

    /// Shows the system prompt. Call it only from the pre-prompt sheet; true when allowed.
    static func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Replaces every scheduled reminder with `schedule`. Called at launch and whenever reminder
    /// settings change. Never asks for permission: without it, nothing is scheduled.
    static func sync(enabled: Bool, schedule: ReminderSchedule) async {
        center.removeAllPendingNotificationRequests()
        guard enabled, await access() == .allowed else { return }
        for (index, slot) in schedule.slots.enumerated() {
            // A newer sync has started (a setting changed again); it schedules its own set.
            guard !Task.isCancelled else { return }
            let content = UNMutableNotificationContent()
            content.title = index == 0 ? ReminderConfig.firstTitle : ReminderConfig.title
            content.body = ReminderConfig.bodies[index % ReminderConfig.bodies.count]
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: slot, repeats: true)
            let request = UNNotificationRequest(identifier: "\(prefix)\(index)", content: content, trigger: trigger)
            try? await center.add(request)
        }
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }
}
