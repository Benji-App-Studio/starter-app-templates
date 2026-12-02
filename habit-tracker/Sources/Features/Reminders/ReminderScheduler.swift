import Foundation
import UserNotifications

/// Per-habit reminders with UserNotifications: on the habit's days, at its time. The system prompt is
/// never shown at launch or cold: `ReminderSetup` shows the app's own pre-prompt first, and only its
/// "Allow notifications" button calls `requestPermission`.
///
/// A habit due every day gets one repeating daily notification; otherwise one weekly notification per
/// scheduled weekday. That keeps well under iOS's limit of 64 pending notifications.
enum ReminderScheduler {
    static let body = "Time to check in. Hold the tile to keep the streak."

    private static var center: UNUserNotificationCenter { .current() }

    /// Asks the system for permission. Only called from the pre-prompt's "Allow notifications".
    static func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert])) ?? false
    }

    /// Where permission stands right now, without asking.
    static func access() async -> NotificationAccess {
        switch await center.notificationSettings().authorizationStatus {
        case .notDetermined: .notAsked
        case .denied: .denied
        default: .allowed
        }
    }

    /// Replaces the habit's reminders, or removes them when reminders are off or it has no time.
    static func sync(_ plan: ReminderPlan, enabled: Bool) async {
        cancel(habitID: plan.habitID)
        guard enabled, let time = plan.time, !plan.days.isEmpty else { return }

        let content = UNMutableNotificationContent()
        content.title = plan.name
        content.body = body

        if plan.days == Weekdays.everyDay {
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: DateComponents(hour: time.hour, minute: time.minute),
                repeats: true
            )
            try? await center.add(UNNotificationRequest(identifier: identifier(plan.habitID, nil), content: content, trigger: trigger))
            return
        }

        for day in plan.days {
            // DateComponents counts weekdays from 1 = Sunday; habits store 0 = Sunday.
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: DateComponents(hour: time.hour, minute: time.minute, weekday: day + 1),
                repeats: true
            )
            try? await center.add(UNNotificationRequest(identifier: identifier(plan.habitID, day), content: content, trigger: trigger))
        }
    }

    /// Clears everything and schedules every habit again.
    static func syncAll(_ plans: [ReminderPlan], enabled: Bool) async {
        cancelAll()
        for plan in plans {
            await sync(plan, enabled: enabled)
        }
    }

    static func cancel(habitID: UUID) {
        let ids = [identifier(habitID, nil)] + Weekdays.everyDay.map { identifier(habitID, $0) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    private static func identifier(_ habitID: UUID, _ weekday: Int?) -> String {
        "habit-\(habitID.uuidString)-\(weekday.map(String.init) ?? "daily")"
    }
}
