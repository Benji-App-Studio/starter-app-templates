import Foundation
import UserNotifications

/// Local notifications for the next week, one per slot on the chosen weekdays. With smart reminders
/// on, a slot within one interval after the last drink is left out, so a reminder only comes when a
/// drink was forgotten; the schedule is rebuilt after every drink. The permission prompt only ever
/// comes from a button the person taps ("Remind me to drink water" or the reminders switch).
enum Reminders {
    private static var center: UNUserNotificationCenter { .current() }
    private static let prefix = "water.reminder."
    private static let trialID = "water.trial-end"
    /// iOS keeps at most 64 pending notifications.
    private static let limit = 60
    private static let daysAhead = 7

    static func access() async -> NotificationAccess {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: .allowed
        case .denied: .denied
        default: .notAsked
        }
    }

    static func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    static func sync(enabled: Bool, schedule: ReminderSchedule, lastDrink: Date?) async {
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard enabled, await access() == .allowed else { return }
        let calendar = Calendar.current
        let now = Date.now
        var count = 0
        for offset in 0..<daysAhead {
            guard let day = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now)) else { continue }
            guard schedule.days.contains(calendar.component(.weekday, from: day)) else { continue }
            for minute in schedule.minutes {
                guard count < limit, !Task.isCancelled else { return }
                guard let fire = calendar.date(byAdding: .minute, value: minute, to: day), fire > now else { continue }
                if schedule.smart, let lastDrink, fire.timeIntervalSince(lastDrink) < Double(schedule.interval * 60) { continue }
                let content = UNMutableNotificationContent()
                content.title = minute == schedule.minutes.first ? ReminderConfig.firstTitle : ReminderConfig.title
                content.body = ReminderConfig.bodies[count % ReminderConfig.bodies.count]
                content.sound = .default
                let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
                let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
                try? await center.add(UNNotificationRequest(identifier: "\(prefix)\(count)", content: content, trigger: trigger))
                count += 1
            }
        }
    }

    /// Two days before a free trial ends, if notifications are allowed (asks once otherwise).
    static func scheduleTrialEnd(_ end: Date) async {
        var allowed = await access() == .allowed
        if !allowed { allowed = await requestPermission() }
        guard allowed else { return }
        guard let fire = Calendar.current.date(byAdding: .day, value: -2, to: end), fire > .now else { return }
        let content = UNMutableNotificationContent()
        content.title = ReminderConfig.trialTitle
        content.body = ReminderConfig.trialBody
        content.sound = .default
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: trialID, content: content, trigger: trigger))
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }
}
