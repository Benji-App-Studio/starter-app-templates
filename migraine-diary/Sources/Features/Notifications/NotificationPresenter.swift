import UserNotifications

/// Shows a notification as a banner when it fires while the app is open, and opens the record a
/// follow-up or nudge is about when it is tapped. The app keeps a strong reference; the
/// notification centre's delegate is weak.
final class NotificationPresenter: NSObject, UNUserNotificationCenterDelegate {
    private var onOpen: (UUID) -> Void = { _ in }

    func install(onOpen: @escaping (UUID) -> Void) {
        self.onOpen = onOpen
        UNUserNotificationCenter.current().delegate = self
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    /// The completion-handler form, not the async one: the async form finishes off the main
    /// thread, and UIKit stops the app when the system's handler runs there.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping @Sendable () -> Void
    ) {
        let raw = response.notification.request.content.userInfo[Reminders.attackKey] as? String
        let id = raw.flatMap(UUID.init(uuidString:))
        Task { @MainActor in
            if let id { self.onOpen(id) }
            completionHandler()
        }
    }
}
