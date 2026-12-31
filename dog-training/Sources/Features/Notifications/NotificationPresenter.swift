import UserNotifications

/// Shows a reminder as a banner when it comes while the app is open. The app keeps a strong reference; the notification centre's delegate is weak.
final class NotificationPresenter: NSObject, UNUserNotificationCenterDelegate {
    func install() {
        UNUserNotificationCenter.current().delegate = self
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
