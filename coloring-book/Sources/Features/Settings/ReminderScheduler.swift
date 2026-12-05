import Foundation
import UserNotifications

/// Local notifications only: the trial reminder and the "time to color" reminders.
enum ReminderScheduler {
    private static let trialID = "trial-reminder"
    private static let coloringPrefix = "coloring-"

    /// Asks for permission if it has not been asked yet. True when notifications can be shown.
    static func authorize() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        default:
            return false
        }
    }

    static func scheduleTrialReminder(inDays days: Int) async -> Bool {
        guard await authorize() else { return false }
        let content = UNMutableNotificationContent()
        content.title = "Your trial ends in \(PaywallConfig.reminderLeadDays) days"
        content.body = "Billing begins after that. You can cancel anytime in Settings."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(days) * 86_400, repeats: false)
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [trialID])
        do {
            try await center.add(UNNotificationRequest(identifier: trialID, content: content, trigger: trigger))
            return true
        } catch {
            return false
        }
    }

    /// One repeating reminder per chosen weekday at the chosen time.
    static func scheduleColoring(minutes: Int, weekdays: Set<Int>) async -> Bool {
        guard await authorize() else { return false }
        cancelColoring()
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = "Time to color"
        content.body = "Today's free page is waiting."
        content.sound = .default
        for weekday in weekdays {
            var when = DateComponents()
            when.weekday = weekday
            when.hour = minutes / 60
            when.minute = minutes % 60
            let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
            try? await center.add(UNNotificationRequest(identifier: "\(coloringPrefix)\(weekday)", content: content, trigger: trigger))
        }
        return true
    }

    static func cancelColoring() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: (1...7).map { "\(coloringPrefix)\($0)" })
    }

    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
