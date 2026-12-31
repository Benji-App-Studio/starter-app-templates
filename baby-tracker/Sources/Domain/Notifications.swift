import Foundation
import UserNotifications

/// Local notifications only: the timer safety net, the parent's reminders and the end of the trial.
/// Nothing leaves the phone.
enum Notifications {
    private static let timerPrefix = "timer."
    private static var center: UNUserNotificationCenter { .current() }

    static func status() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    /// Asks the system once; after that it answers what the person chose.
    @discardableResult
    static func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    // MARK: Timer safety net

    /// "Is the timer still running?", once a feed or pump timer reaches an hour, or a sleep five, counting
    /// the time that was already banked. `owner` reads "Mia's" or "Your". A stopped timer takes it back.
    static func checkTimer(of entry: LogEntry, owner: String) {
        guard entry.isRunning else { return cancelTimerChecks([entry.id]) }
        let hours = entry.kind.isSleep ? 5 : 1
        let left = TimeInterval(hours * 3600) - entry.duration()
        let name = entry.kind.title.lowercased()
        let notice = PlannedNotice(
            id: timerPrefix + entry.id.uuidString,
            title: "Is the \(name) timer still running?",
            body: "\(owner) \(name) timer has been on for \(hours == 1 ? "an hour" : "\(hours) hours"). Stop or adjust it in \(AppConfig.name).",
            moment: .once(.now.addingTimeInterval(left)))
        cancelTimerChecks([entry.id])
        if left > 0 { center.add(notice.request) }
    }

    static func cancelTimerChecks(_ entries: [UUID]) {
        let ids = entries.map { timerPrefix + $0.uuidString }
        center.removePendingNotificationRequests(withIdentifiers: ids)
        center.removeDeliveredNotifications(withIdentifiers: ids)
    }

    // MARK: Reminders

    /// Swaps every pending notice whose id starts with `prefix` for the new ones.
    static func replace(prefix: String, with notices: [PlannedNotice]) async {
        let old = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        guard !Task.isCancelled else { return }
        center.removePendingNotificationRequests(withIdentifiers: old)
        for notice in notices { try? await center.add(notice.request) }
    }

    static func removeEverything() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }
}
