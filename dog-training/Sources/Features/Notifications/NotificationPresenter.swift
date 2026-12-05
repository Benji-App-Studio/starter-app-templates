import UserNotifications

/// Shows a notification as a banner when it fires while the app is open, so the goal alert is
/// never missed. The app keeps a strong reference; the notification centre's delegate is weak.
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
