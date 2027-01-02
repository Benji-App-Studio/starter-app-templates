import Foundation
import UserNotifications

/// What the reminders depend on. When it changes, they are planned again.
struct ReminderPlan: Equatable {
    var period = false, leadDays = 2, fertile = false, daily = false, hour = 20, isQuiet = true
    var expectedStart: Day?
    var fertileStart: Day?
    var today: Day
    /// Something is written for today already.
    var isTodayWritten = false
    /// The app is away while iOS asks, and while someone allows notifications in Settings. The plan is made after that.
    var isActive = true

    struct Item: Equatable { let id: String, at: DateComponents, title: String, body: String }

    /// Every notification that lies ahead. Pure, so it can be tested.
    func items(now: Date = .now) -> [Item] {
        var items: [Item] = []
        func add(_ id: String, _ day: Day, _ words: (title: String, body: String)) {
            let at = day.components(hour: hour)
            guard let date = Calendar.current.date(from: at), date > now else { return }
            items.append(Item(id: id, at: at, title: words.title, body: words.body))
        }
        if period, let expectedStart { add(Reminders.periodID, expectedStart - leadDays, ReminderConfig.period(days: leadDays, isQuiet: isQuiet)) }
        if fertile, let fertileStart { add(Reminders.fertileID, fertileStart, ReminderConfig.fertile(isQuiet: isQuiet)) }
        if daily { for offset in (isTodayWritten ? 1 : 0)..<14 { add("\(Reminders.dailyID).\(offset)", today + offset, ReminderConfig.daily(isQuiet: isQuiet)) } }
        return items
    }
}

/// The only code that talks to UserNotifications. The question of iOS comes only after a tap in the app.
enum Reminders {
    static let periodID = "period-coming"
    static let fertileID = "fertile-window"
    /// An older version used this id for a reminder that came every day, also when the day was written.
    static let dailyID = "daily-log"
    private static var center: UNUserNotificationCenter { .current() }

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

    static func sync(_ plan: ReminderPlan) async {
        let old = await center.pendingNotificationRequests().map(\.identifier).filter { $0 == periodID || $0 == fertileID || $0.hasPrefix(dailyID) }
        center.removePendingNotificationRequests(withIdentifiers: old)
        guard await access() == .allowed else { return }
        for item in plan.items() {
            guard !Task.isCancelled else { return }
            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default
            try? await center.add(UNNotificationRequest(identifier: item.id, content: content, trigger: UNCalendarNotificationTrigger(dateMatching: item.at, repeats: false)))
        }
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }
}
