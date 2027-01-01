import Foundation
import UserNotifications

/// Every notification the app sends: the mealtimes the person turned on, and the end of a fast. iOS is
/// asked for permission only from a button that says so, never cold.
///
/// What iOS has waiting is always made again from a `ReminderPlan`: when something in it changes, when the
/// app comes back, and when permission is given. So nothing old is left behind.
enum Reminders {
    private static var center: UNUserNotificationCenter { .current() }
    private static var plan: ReminderPlan?
    private static var work: Task<Void, Never>?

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
        if granted, let plan { apply(plan) }
        return granted ? .granted : .denied
    }

    /// Replaces everything that waits with this plan. A newer plan ends the work on an older one.
    static func apply(_ next: ReminderPlan) {
        plan = next
        let earlier = work
        earlier?.cancel()
        work = Task {
            await earlier?.value
            guard await currentPermission() == .granted, !Task.isCancelled else { return }
            center.removeAllPendingNotificationRequests()
            for notice in next.notices(after: .now) {
                guard !Task.isCancelled else { return }
                try? await center.add(request(notice))
            }
        }
    }

    static func cancelAll() {
        plan = nil
        work?.cancel()
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }

    private static func request(_ notice: ReminderPlan.Notice) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = notice.title
        content.body = notice.body
        content.sound = .default
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: notice.date)
        return UNNotificationRequest(identifier: notice.id, content: content,
                                     trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
    }
}
