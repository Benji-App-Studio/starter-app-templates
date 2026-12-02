import Foundation
import UserNotifications

/// The two notifications: an alert the moment the running fast reaches its goal, and a daily nudge
/// at the usual start time. Both are off until switched on; permission is asked only then.
enum Reminders {
    private static let goalID = "fast-goal"
    private static let startID = "fast-start-reminder"
    private static var center: UNUserNotificationCenter { .current() }

    /// True when notifications are allowed. Asks only when the person has not answered yet.
    static func ensurePermission() async -> Bool {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        default:
            return false
        }
    }

    /// One alert at the moment the running fast reaches its goal. Replaces any earlier one.
    static func scheduleGoal(at date: Date, goalHours: Int) async {
        cancelGoal()
        let interval = date.timeIntervalSinceNow
        guard interval > 1 else { return }
        let content = UNMutableNotificationContent()
        content.title = "\(goalHours) hours done"
        content.body = "Your fast reached its goal. Open \(AppConfig.name) to end it and keep the streak."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: goalID, content: content, trigger: trigger))
    }

    static func cancelGoal() {
        center.removePendingNotificationRequests(withIdentifiers: [goalID])
    }

    /// A daily nudge at the usual start time. Replaces any earlier one.
    static func scheduleStart(hour: Int, minute: Int) async {
        cancelStart()
        let content = UNMutableNotificationContent()
        content.title = "Time to start your fast"
        content.body = "Last meal done? Start the timer and the ring takes it from here."
        content.sound = .default
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: startID, content: content, trigger: trigger))
    }

    static func cancelStart() {
        center.removePendingNotificationRequests(withIdentifiers: [startID])
    }
}
