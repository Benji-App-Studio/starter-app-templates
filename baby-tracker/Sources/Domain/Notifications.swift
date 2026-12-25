import Foundation
import UserNotifications

/// Local notifications only: the timer safety net and the parent's reminders. Nothing leaves the phone.
enum Notifications {
    static var center: UNUserNotificationCenter { .current() }

    static func status() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    @discardableResult
    static func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    // MARK: Timer safety net

    /// "Forgot a timer was running?" `owner` reads "Mia's" or "Your".
    /// Fires if a feed or pump timer runs over an hour, or sleep over five.
    static func scheduleTimerCheck(for entry: LogEntry, owner: String) {
        let limit: TimeInterval = entry.kind.isSleep ? 5 * 3600 : 3600
        let content = UNMutableNotificationContent()
        content.title = "Is the \(entry.kind.title.lowercased()) timer still running?"
        content.body = entry.kind.isSleep
            ? "\(owner) sleep timer has been on for 5 hours. Stop it if the sleep is over."
            : "\(owner) \(entry.kind.title.lowercased()) timer has been on for an hour. Stop or adjust it in \(AppConfig.name)."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: limit, repeats: false)
        center.add(UNNotificationRequest(identifier: timerID(entry), content: content, trigger: trigger))
    }

    static func cancelTimerCheck(for entry: LogEntry) {
        center.removePendingNotificationRequests(withIdentifiers: [timerID(entry)])
    }

    private static func timerID(_ entry: LogEntry) -> String { "timer.\(entry.id.uuidString)" }

    // MARK: Reminders

    static func add(id: String, title: String, body: String, at date: Date) {
        guard date > .now else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    static func addDaily(id: String, title: String, body: String, minutes: Int) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: minutes / 60, minute: minutes % 60), repeats: true)
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    static func removeAll(prefix: String) async {
        let pending = await center.pendingNotificationRequests()
        let ids = pending.map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    static func removeEverything() {
        center.removeAllPendingNotificationRequests()
    }
}
