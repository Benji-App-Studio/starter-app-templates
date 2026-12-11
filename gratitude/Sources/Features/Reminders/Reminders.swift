import Foundation
import UserNotifications

/// Local notifications only: the daily reminder slots and the trial-ending notice.
enum Reminders {
    private static let trialID = "trial.ending"

    static func permission() async -> NotificationPermission {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral: return .granted
        case .denied: return .needsSettings
        default: return .notAsked
        }
    }

    /// Asks once; later calls report the stored answer.
    static func requestPermission() async -> NotificationPermission {
        let current = await permission()
        guard current == .notAsked else { return current }
        let granted = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        return granted ? .granted : .denied
    }

    /// Replaces every daily reminder with the slots that are on.
    static func schedule(_ slots: [ReminderSlot]) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ReminderSlot.Kind.allCases.map(identifier))
        guard await permission() == .granted else { return }
        for slot in slots where slot.isOn {
            let content = UNMutableNotificationContent()
            content.title = slot.kind.message.title
            content.body = slot.kind.message.body
            content.sound = .default
            var parts = DateComponents()
            parts.hour = slot.minutes / 60
            parts.minute = slot.minutes % 60
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)
            try? await center.add(UNNotificationRequest(identifier: identifier(slot.kind), content: content, trigger: trigger))
        }
    }

    /// Two days before a trial ends, as the paywall timeline promises.
    static func scheduleTrialEnding(start: Date, trialDays: Int) async {
        guard await permission() == .granted else { return }
        let reminderDay = max(trialDays - 2, 1)
        guard let date = Calendar.current.date(byAdding: .day, value: reminderDay, to: start),
              date > .now else { return }
        let content = UNMutableNotificationContent()
        content.title = "Your free trial ends soon"
        content.body = "It ends in \(trialDays - reminderDay) days. Keep Premium, or cancel anytime in Settings."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: date.timeIntervalSinceNow, repeats: false)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: trialID, content: content, trigger: trigger))
    }

    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    private static func identifier(_ kind: ReminderSlot.Kind) -> String {
        "reminder.\(kind.rawValue)"
    }
}
