import Foundation
import UserNotifications

/// The daily Kegel reminder, scheduled locally on the chosen weekdays. iOS is asked for permission
/// only from the app's own screens (the onboarding reminder step and the switch in Settings).
enum Reminders {
    private static let prefix = "kegel-"
    private static var center: UNUserNotificationCenter { .current() }

    /// Reads the current state without asking.
    static func currentPermission() async -> NotificationPermission {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: .granted
        case .denied: .needsSettings
        default: .notAsked
        }
    }

    /// Shows the system prompt if iOS can still ask; otherwise reports where things stand.
    static func requestPermission() async -> NotificationPermission {
        let current = await currentPermission()
        guard current == .notAsked else { return current }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        return granted ? .granted : .denied
    }

    /// Replaces the reminders with one per chosen weekday, or clears them when off.
    static func apply(_ reminder: KegelReminder) async {
        cancelAll()
        guard reminder.isOn else { return }
        for weekday in reminder.weekdays {
            let content = UNMutableNotificationContent()
            content.title = "Time for your Kegels"
            content.body = "About three minutes. Today's session is ready when you are."
            content.sound = .default
            var components = DateComponents()
            components.weekday = weekday
            components.hour = reminder.hour
            components.minute = reminder.minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            try? await center.add(UNNotificationRequest(identifier: "\(prefix)\(weekday)", content: content, trigger: trigger))
        }
    }

    static func cancelAll() {
        center.removePendingNotificationRequests(withIdentifiers: (1...7).map { "\(prefix)\($0)" })
    }
}
