import Foundation
import UserNotifications

/// Local notifications for a session or break. The system prompt appears once, over the
/// welcome screen of the story, and again only from the alerts switch in Settings.
enum SessionAlerts {
    private static var center: UNUserNotificationCenter { .current() }

    static func isAuthorized() async -> Bool {
        await currentPermission() == .granted
    }

    /// Reads the current state without asking.
    static func currentPermission() async -> AlertPermission {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: .granted
        case .denied: .needsSettings
        default: .notAsked
        }
    }

    /// Shows the system prompt if iOS can still ask; otherwise reports where things stand.
    static func requestPermission() async -> AlertPermission {
        let current = await currentPermission()
        guard current == .notAsked else { return current }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        return granted ? .granted : .denied
    }

    /// Schedules the alert and returns the id needed to cancel it, or nil when it could not be added.
    static func schedule(_ alert: SessionAlert, name: String, at date: Date) async -> String? {
        let interval = date.timeIntervalSinceNow
        guard interval > 0 else { return nil }
        let content = UNMutableNotificationContent()
        content.title = alert.title
        content.body = alert.body(name: name)
        content.sound = .default
        let id = UUID().uuidString
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        do {
            try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            return id
        } catch {
            return nil
        }
    }

    static func cancel(_ id: String?) {
        guard let id else { return }
        center.removePendingNotificationRequests(withIdentifiers: [id])
    }
}
