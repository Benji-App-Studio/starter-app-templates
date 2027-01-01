import Foundation
import UserNotifications

/// Local notifications for the next week, one per slot on the chosen weekdays. Once today's glass is full, the rest of
/// today stays quiet. With smart reminders on, a slot within one interval after the last drink is left out. The plan is
/// made again after every drink. The permission question only ever comes from a button the person taps.
enum Reminders {
    private static var center: UNUserNotificationCenter { .current() }
    private static let prefix = "water.reminder."
    private static let trialID = "water.trial-end"
    static let category = "water.reminder"
    static let logAction = "water.log"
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

    /// Gives every reminder its "Log a glass" button.
    static func registerActions() {
        let log = UNNotificationAction(identifier: logAction, title: ReminderConfig.logAction)
        center.setNotificationCategories([UNNotificationCategory(identifier: category, actions: [log], intentIdentifiers: [])])
    }

    static func sync(_ state: ReminderState, lastDrink: Date?, isFullToday: Bool) async {
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard state.enabled, await access() == .allowed else { return }
        for (count, slot) in slots(state.schedule, lastDrink: lastDrink, isFullToday: isFullToday, now: .now).enumerated() {
            guard !Task.isCancelled else { return }
            let content = UNMutableNotificationContent()
            content.title = slot.isMorning ? ReminderConfig.firstTitle : ReminderConfig.title
            content.body = slot.isMorning ? ReminderConfig.firstBody : ReminderConfig.bodies[count % ReminderConfig.bodies.count]
            content.sound = .default
            content.categoryIdentifier = category
            try? await center.add(request("\(prefix)\(count)", content, at: slot.date))
        }
    }

    struct Slot: Equatable {
        let date: Date
        /// The first one of a day that starts in the morning.
        let isMorning: Bool
    }

    /// Every moment of the next week at which a reminder is due.
    static func slots(_ schedule: ReminderSchedule, lastDrink: Date?, isFullToday: Bool, now: Date,
                      calendar: Calendar = .current) -> [Slot] {
        var result: [Slot] = []
        let minutes = schedule.minutes
        // Starts yesterday: an evening that ends after midnight still has slots today.
        for offset in -1..<daysAhead {
            guard let day = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now)),
                  schedule.days.contains(calendar.component(.weekday, from: day)) else { continue }
            for minute in minutes {
                guard result.count < limit else { return result }
                guard let real = calendar.date(byAdding: .day, value: minute / (24 * 60), to: day),
                      let fire = calendar.date(bySettingHour: minute / 60 % 24, minute: minute % 60, second: 0, of: real),
                      fire > now else { continue }
                if isFullToday, calendar.isDate(fire, inSameDayAs: now) { continue }
                if schedule.smart, let lastDrink, fire.timeIntervalSince(lastDrink) < Double(schedule.interval * 60) { continue }
                result.append(Slot(date: fire, isMorning: minute == minutes.first && (4 * 60..<11 * 60).contains(minute)))
            }
        }
        return result
    }

    /// Two days before a free trial ends, if notifications are allowed (asks once otherwise).
    static func scheduleTrialEnd(_ end: Date) async {
        var allowed = await access() == .allowed
        if !allowed { allowed = await requestPermission() }
        guard allowed, let fire = Calendar.current.date(byAdding: .day, value: -2, to: end), fire > .now else { return }
        let content = UNMutableNotificationContent()
        content.title = ReminderConfig.trialTitle
        content.body = ReminderConfig.trialBody
        content.sound = .default
        try? await center.add(request(trialID, content, at: fire))
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    private static func request(_ id: String, _ content: UNNotificationContent, at date: Date) -> UNNotificationRequest {
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        return UNNotificationRequest(identifier: id, content: content, trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
    }
}
