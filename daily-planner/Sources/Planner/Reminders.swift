import UIKit
import UserNotifications

/// Local task alerts. Whenever a task changes or the app comes forward, the next 60 alerts within 30
/// days are worked out again, and only what is different is changed in iOS. iOS keeps at most 64 pending; the rest follow when the app is opened.
enum Reminders {
    private static let taskPrefix = "task-"
    private static let trialID = "trial-ending"
    private static let horizonDays = 30
    private static let limit = 60
    private static var center: UNUserNotificationCenter { .current() }

    static func currentPermission() async -> NotificationPermission {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: .granted
        case .denied: .needsSettings
        default: .notAsked
        }
    }

    /// Shows the system prompt if iOS can still ask. Call it only after somebody asked for an alert.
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

        var parts: DateComponents { Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date) }

        func isSame(as request: UNNotificationRequest) -> Bool {
            request.identifier == id && request.content.title == title && request.content.body == body
                && (request.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() == date
        }
    }

    private static var running: Task<Void, Never>?

    /// Rebuilds all alerts. A newer call stops an older one, so two quick changes cannot mix.
    static func reschedule(tasks: [PlannerTask], enabled: Bool, now: Date = .now) async {
        let pending = enabled ? upcoming(tasks: tasks, now: now) : []
        let before = running
        before?.cancel()
        let job = Task {
            await before?.value
            guard !Task.isCancelled else { return }
            // A few seconds more when the app is left right after a change.
            let time = UIApplication.shared.beginBackgroundTask()
            await rebuild(pending, enabled: enabled)
            UIApplication.shared.endBackgroundTask(time)
        }
        running = job
        await job.value
    }

    private static func rebuild(_ pending: [Pending], enabled: Bool) async {
        let allowed = await currentPermission() == .granted
        let wanted = enabled && allowed ? pending : []
        let old = await center.pendingNotificationRequests().filter { $0.identifier.hasPrefix(taskPrefix) }
        let same = Set(wanted.filter { item in old.contains(where: item.isSame) }.map(\.id))
        center.removePendingNotificationRequests(withIdentifiers: old.map(\.identifier).filter { !same.contains($0) })
        for item in wanted where !same.contains(item.id) {
            guard !Task.isCancelled else { return }
            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: item.parts, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: item.id, content: content, trigger: trigger))
        }
    }

    private static func upcoming(tasks: [PlannerTask], now: Date) -> [Pending] {
        var result: [Pending] = []
        // Yesterday too: a late evening can still ring after midnight.
        for offset in -1...horizonDays {
            let day = PlanDay.adding(offset, to: now)
            for task in tasks where task.occurs(on: day) && !task.isDone(on: day) {
                for alert in Set(task.alerts) {
                    // A post has no length, so its end is its start.
                    if task.duration == 0, alert == .atEnd, task.alerts.contains(.atStart) { continue }
                    let minute = task.startMinute + alert.offset(duration: task.duration)
                    let date = PlanDay.date(day: day, minute: minute)
                    guard date > now else { continue }
                    result.append(Pending(id: "\(taskPrefix)\(task.id.uuidString)-\(PlanDay.key(day))-\(alert.id)",
                                          title: task.title, body: body(task, alert), date: date))
                }
            }
            if result.count > limit * 2 { break }
        }
        return Array(result.sorted { $0.date < $1.date }.prefix(limit))
    }

    private static func body(_ task: PlannerTask, _ alert: TaskAlert) -> String {
        switch (alert, task.anchor) {
        case (.atStart, .rise): "Your line is up. See what hangs on it today."
        case (.atStart, .windDown): "That was the day. What is left can wait."
        case (.atStart, _): "Now, until \(TimeText.clock(task.endMinute))."
        case (.atEnd, _): "Time is up. Fold it?"
        case (.before(1440), _): "Tomorrow at \(TimeText.clock(task.startMinute))."
        case (.before(let minutes), _): "In \(DurationText.long(minutes)), at \(TimeText.clock(task.startMinute))."
        }
    }

    /// A reminder the day before the free trial converts, from the Pro welcome screen.
    static func scheduleTrialReminder(trialDays: Int) async {
        cancelTrialReminder()
        guard await currentPermission() == .granted else { return }
        let content = UNMutableNotificationContent()
        content.title = "Last free day of Pro"
        content.body = "\(AppConfig.name) Pro is paid from tomorrow on. You can stop it in your App Store settings."
        content.sound = .default
        let seconds = Double(max(trialDays - 1, 1)) * 86_400
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: trialID, content: content, trigger: trigger))
    }

    static func cancelTrialReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [trialID])
    }
}
