import UserNotifications

/// Shows a reminder also while the app is open. iOS keeps its delegate weakly, so the app holds this one.
final class ReminderBanner: NSObject, UNUserNotificationCenterDelegate {
    func install() { UNUserNotificationCenter.current().delegate = self }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
