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

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        guard let raw = response.notification.request.content.userInfo[Reminders.attackKey] as? String,
              let id = UUID(uuidString: raw) else { return }
        await open(id)
    }

    private func open(_ id: UUID) {
        onOpen(id)
    }
}
