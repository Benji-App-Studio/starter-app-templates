import Foundation
import UserNotifications

/// Local notifications for the end of a session or break. The system prompt is only shown after
/// the app's own pre-prompt (`AlertsPrompt`), never on first launch.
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
    static func schedule(_ phase: TimerPhase, label: String, at date: Date) async -> String? {
        let interval = date.timeIntervalSinceNow
        guard interval > 0 else { return nil }
        let content = UNMutableNotificationContent()
        switch phase {
        case .focus:
            content.title = "Session done"
            content.body = "\(label) is saved. Time for a break."
        case .rest:
            content.title = "Break over"
            content.body = "Ready for the next session?"
        }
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
