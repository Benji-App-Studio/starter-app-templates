import Foundation
import UserNotifications

/// Local task alerts. Rather than keep one notification per task in step with every edit, the
/// whole set is rebuilt from the tasks for the next week whenever a task changes or the app comes
/// forward. iOS keeps at most 64 pending; we stay under that.
enum Reminders {
    private static let taskPrefix = "task-"
    private static let trialID = "trial-ending"
    private static let horizonDays = 7
    private static let limit = 60
    private static var center: UNUserNotificationCenter { .current() }

    static func currentPermission() async -> NotificationPermission {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: .granted
        case .denied: .needsSettings
        default: .notAsked
        }
    }

    /// Shows the system prompt if iOS can still ask. Only the app's own pre-prompt calls this.
    static func requestPermission() async -> NotificationPermission {
        let current = await currentPermission()
        guard current == .notAsked else { return current }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        return granted ? .granted : .denied
    }

    /// One pending alert, worked out from a task before any `await` so no model object crosses.
    private struct Pending: Sendable {
        let id: String
        let title: String
        let body: String
        let date: Date
    }

    static func reschedule(tasks: [PlannerTask], enabled: Bool, now: Date = .now) async {
        let pending = enabled ? upcoming(tasks: tasks, now: now) : []
        let existing = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(taskPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: existing)
        guard enabled, await currentPermission() == .granted else { return }
        for item in pending {
            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default
            let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: item.date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: item.id, content: content, trigger: trigger))
        }
    }

    private static func upcoming(tasks: [PlannerTask], now: Date) -> [Pending] {
        var result: [Pending] = []
        for offset in -1...horizonDays {
            let day = PlanDay.adding(offset, to: now)
            for task in tasks where task.occurs(on: day) && !task.isDone(on: day) {
                for alert in task.alerts {
                    let minute = task.startMinute + alert.offset(duration: task.duration)
                    let date = PlanDay.date(day: day, minute: minute)
                    guard date > now else { continue }
                    let body: String = switch alert {
                    case .atStart: "Starting now · \(TimeText.range(start: task.startMinute, duration: task.duration))"
                    case .atEnd: "Time to wrap up."
                    case .before(let minutes): "Starts in \(DurationText.long(minutes))."
                    }
                    result.append(Pending(id: "\(taskPrefix)\(task.id.uuidString)-\(PlanDay.key(day))-\(alert.id)",
                                          title: task.title, body: body, date: date))
                }
            }
        }
        return Array(result.sorted { $0.date < $1.date }.prefix(limit))
    }

    /// A reminder the day before the free trial converts, from the Pro welcome screen.
    static func scheduleTrialReminder(trialDays: Int) async {
        cancelTrialReminder()
        guard await currentPermission() == .granted else { return }
        let content = UNMutableNotificationContent()
        content.title = "Your free trial ends tomorrow"
        content.body = "Dayline Pro renews tomorrow. Manage it any time in your App Store settings."
        content.sound = .default
        let seconds = Double(max(trialDays - 1, 1)) * 86_400
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: trialID, content: content, trigger: trigger))
    }

    static func cancelTrialReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [trialID])
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }
}
