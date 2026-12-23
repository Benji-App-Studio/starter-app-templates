import Foundation
import UserNotifications

/// Every notification the app sends: the daily workout reminder and, when a free trial starts,
/// one reminder the day before it ends. iOS is asked for permission only from the app's own
/// screens (the reminder page of the paywall, the switch in Settings), never cold at launch.
enum Reminders {
    private static let dailyID = "workout-daily"
    private static let trialID = "trial-ending"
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

    /// Replaces the daily workout reminder, or clears it when off.
    static func applyDaily(_ reminder: DailyReminder) async {
        center.removePendingNotificationRequests(withIdentifiers: [dailyID])
        guard reminder.isOn else { return }
        let content = UNMutableNotificationContent()
        content.title = "Your brain workout is ready"
        content.body = "A few quick games keep your streak going. Pip is waiting."
        content.sound = .default
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: DateComponents(hour: reminder.hour, minute: reminder.minute), repeats: true)
        try? await center.add(UNNotificationRequest(identifier: dailyID, content: content, trigger: trigger))
    }

    /// One notification a day before a free trial of `days` days ends. Needs permission, which the
    /// paywall's reminder page asks for.
    static func scheduleTrialEnding(trialDays: Int, from start: Date = .now) async {
        center.removePendingNotificationRequests(withIdentifiers: [trialID])
        guard trialDays > 1,
              let fireDate = Calendar.current.date(byAdding: .day, value: trialDays - 1, to: start) else { return }
        let content = UNMutableNotificationContent()
        content.title = "Your free trial ends tomorrow"
        content.body = "Keep Brightwit Pro, or cancel any time in your App Store settings."
        content.sound = .default
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: trialID, content: content, trigger: trigger))
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }
}
