import Foundation
import UserNotifications

/// The workout reminder: one repeating notification per chosen weekday at the chosen time. iOS is
/// asked for permission only from Rally's own screens (the reminder step and the Settings switch).
enum Reminders {
    private static let prefix = "workout-"
    private static var center: UNUserNotificationCenter { .current() }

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

    /// Replaces the reminders from the current settings, or clears them when off.
    static func apply(isOn: Bool, weekdays: Set<Int>, minutes: Int, partner: Partner, name: String) async {
        cancelAll()
        guard isOn else { return }
        for weekday in weekdays {
            let content = UNMutableNotificationContent()
            content.title = "Seven minutes with \(partner.name)"
            content.body = "Your workout is ready, \(name). One short session keeps your streak going."
            content.sound = .default
            var components = DateComponents()
            components.weekday = weekday
            components.hour = minutes / 60
            components.minute = minutes % 60
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            try? await center.add(UNNotificationRequest(identifier: "\(prefix)\(weekday)", content: content, trigger: trigger))
        }
    }

    static func cancelAll() {
        center.removePendingNotificationRequests(withIdentifiers: (1...7).map { "\(prefix)\($0)" })
    }
}
