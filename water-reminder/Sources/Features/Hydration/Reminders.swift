import Foundation
import UserNotifications

/// Daily local notifications between the first and last reminder. Permission is asked only when the
/// person switches reminders on (Settings or the plan step), never at launch.
enum Reminders {
    private static var center: UNUserNotificationCenter { .current() }
    private static let prefix = "sipwell.reminder."

    static func requestPermission() async -> ReminderPermission {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return .granted
        case .denied:
            return .needsSettings
        default:
            let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
            return granted ? .granted : .denied
        }
    }

    /// Replaces every scheduled reminder with `schedule`. Called at launch and whenever reminder
    /// settings change. Never asks for permission: without it, nothing is scheduled.
    static func sync(enabled: Bool, schedule: ReminderSchedule) async {
        center.removeAllPendingNotificationRequests()
        guard enabled else { return }
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            break
        default:
            return
        }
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
