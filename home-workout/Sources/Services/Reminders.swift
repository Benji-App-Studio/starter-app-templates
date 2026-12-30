import Foundation
import UserNotifications

/// The workout reminder: one repeating notification per chosen weekday at the chosen time. iOS is
/// asked for permission only from Rally's own screens (the reminder step and the Settings switch).
enum Reminders {
    private static let prefix = "workout-"
    private static var center: UNUserNotificationCenter { .current() }
    private static var update: Task<Void, Never>?

    /// Shows the system prompt if iOS can still ask. True when notifications are allowed.
    static func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    static func isAllowed() async -> Bool {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: true
        default: false
        }
    }

    /// Makes the reminders match the settings, or clears them when they are off. A new call stops
    /// the one before it and waits for it, so quick changes never leave an old day behind.
    static func apply(_ model: AppModel) {
        let before = update
        before?.cancel()
        update = Task {
            await before?.value
            guard !Task.isCancelled else { return }
            center.removePendingNotificationRequests(withIdentifiers: (1...7).map { "\(prefix)\($0)" })
            guard model.reminderOn else { return }
            let content = UNMutableNotificationContent()
            content.title = "Seven minutes with \(model.partner.name)"
            content.body = "\(model.addressing("Your workout is ready")). One short session keeps your streak going."
            content.sound = .default
            for weekday in model.workoutDays where !Task.isCancelled {
                var components = DateComponents()
                components.weekday = weekday
                components.hour = model.reminderMinutes / 60
                components.minute = model.reminderMinutes % 60
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
                try? await center.add(UNNotificationRequest(identifier: "\(prefix)\(weekday)", content: content, trigger: trigger))
            }
        }
    }
}
