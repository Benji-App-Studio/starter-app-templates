import Foundation
import UserNotifications

/// The only code that talks to UserNotifications. One reminder when the candle is out, and one at the usual start for
/// each of the next days, but never for an evening on which the candle burns already. The plan is made again with every
/// change. The question of iOS comes only after a tap in the app.
enum Reminders {
    private static var center: UNUserNotificationCenter { .current() }
    private static let goalID = "fast-goal"
    private static let startPrefix = "fast-start."
    /// The repeating reminder of an older version. It also rang while a fast was running.
    private static let oldStartID = "fast-start-reminder"
    private static let daysAhead = 14
    static let startCategory = "fast.start"
    static let goalCategory = "fast.goal"
    static let lightAction = "fast.light"
    static let endAction = "fast.end"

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

    static func registerActions() {
        let light = UNNotificationAction(identifier: lightAction, title: ReminderConfig.lightAction)
        let end = UNNotificationAction(identifier: endAction, title: ReminderConfig.endAction)
        center.setNotificationCategories([
            UNNotificationCategory(identifier: startCategory, actions: [light], intentIdentifiers: []),
            UNNotificationCategory(identifier: goalCategory, actions: [end], intentIdentifiers: []),
        ])
    }

    /// `goal` is when the burning candle is out, `goalHours` its length.
    static func sync(_ state: ReminderState, goal: Date?, goalHours: Int, now: Date = .now) async {
        let old = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(startPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: old + [goalID, oldStartID])
        guard await access() == .allowed, !Task.isCancelled else { return }
        if state.atGoal, let goal, goal > now {
            await add(goalID, at: goal, title: ReminderConfig.goalTitle, body: ReminderConfig.goalBody(hours: goalHours), category: goalCategory)
        }
        guard state.atStart else { return }
        for (index, date) in startDates(state, goal: goal, now: now).enumerated() {
            guard !Task.isCancelled else { return }
            let end = FastFormat.time(date.addingTimeInterval(Double(state.hours) * 3600))
            await add("\(startPrefix)\(index)", at: date, title: ReminderConfig.startTitle, body: ReminderConfig.startBody(hours: state.hours, end: end), category: startCategory)
        }
    }

    /// The next evenings that need a reminder. While a candle burns, the ones before it is out are left away.
    static func startDates(_ state: ReminderState, goal: Date?, now: Date, calendar: Calendar = .current) -> [Date] {
        (0..<daysAhead).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: now),
                  let date = calendar.date(bySettingHour: state.startHour, minute: state.startMinute, second: 0, of: day),
                  date > max(now, goal ?? now) else { return nil }
            return date
        }
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }

    private static func add(_ id: String, at date: Date, title: String, body: String, category: String) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = category
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)))
    }
}
