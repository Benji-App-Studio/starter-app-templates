import Foundation
import UserNotifications

/// Every notification the app sends: the training reminder on the chosen days, and a notice before
/// each calendar event that asks for one. iOS is asked for permission only from the app's own
/// screens ("Stay on track!", the reminder switch, an event's notification), never cold.
enum Reminders {
    private static let trainingPrefix = "training-"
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

    /// Replaces the training reminders with one per chosen weekday, or clears them when off.
    static func applyTraining(_ reminder: TrainingReminder, dogName: String) async {
        cancelTraining()
        guard reminder.isOn else { return }
        for weekday in reminder.weekdays {
            let content = UNMutableNotificationContent()
            content.title = "Training time"
            content.body = "A few minutes with \(dogName) keeps the plan moving. Today's steps are ready."
            content.sound = .default
            var components = DateComponents()
            components.weekday = weekday
            components.hour = reminder.hour
            components.minute = reminder.minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            try? await center.add(UNNotificationRequest(identifier: "\(trainingPrefix)\(weekday)", content: content, trigger: trigger))
        }
    }

    static func cancelTraining() {
        center.removePendingNotificationRequests(withIdentifiers: (1...7).map { "\(trainingPrefix)\($0)" })
    }

    /// One notification ahead of an event, repeating with the event. Replaces any earlier one.
    static func scheduleEvent(id: String, title: String, date: Date, repeats: EventRepeat, minutesBefore: Int?) async {
        cancelEvent(id: id)
        guard let minutesBefore else { return }
        let fireDate = date.addingTimeInterval(TimeInterval(-minutesBefore * 60))
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = minutesBefore == 0
            ? "Starting now."
            : "Coming up at \(date.formatted(date: .omitted, time: .shortened))."
        content.sound = .default
        let calendar = Calendar.current
        let components: DateComponents
        switch repeats {
        case .none: components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        case .daily: components = calendar.dateComponents([.hour, .minute], from: fireDate)
        case .weekly: components = calendar.dateComponents([.weekday, .hour, .minute], from: fireDate)
        case .monthly: components = calendar.dateComponents([.day, .hour, .minute], from: fireDate)
        case .yearly: components = calendar.dateComponents([.month, .day, .hour, .minute], from: fireDate)
        }
        if repeats == .none, fireDate < .now { return }
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: repeats != .none)
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    static func cancelEvent(id: String) {
        center.removePendingNotificationRequests(withIdentifiers: [id])
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }
}
