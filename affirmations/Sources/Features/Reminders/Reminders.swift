import Foundation
import UserNotifications

/// Local notifications: affirmations spread through the day, plus the one-off trial and widget
/// nudges. iOS keeps at most 64 pending requests per app, so affirmations are queued a few days
/// ahead and topped up each time the app comes to the front.
enum Reminders {
    private static let prefix = "affirmation-"
    private static let trialID = "trial-ending"
    /// Stays under the system's 64, leaving room for the one-off notifications.
    private static let budget = 60
    private static var center: UNUserNotificationCenter { .current() }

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
        return granted ? .granted : .denied
    }

    /// Replaces every queued affirmation with a fresh run from now on. `lines` is the feed's own
    /// list, so reminders follow the chosen topic, the name and the muted words.
    static func schedule(plan: ReminderPlan, lines: [String], now: Date = .now) async {
        await cancelAffirmations()
        guard plan.isOn, !lines.isEmpty, await currentPermission() == .granted else { return }
        let times = fireDates(plan: plan, now: now)
        var pool = lines.shuffled()
        for (index, date) in times.enumerated() {
            if pool.isEmpty { pool = lines.shuffled() }
            let content = UNMutableNotificationContent()
            content.title = AppConfig.name
            content.body = pool.removeLast()
            content.sound = .default
            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: "\(prefix)\(index)", content: content, trigger: trigger))
        }
    }

    /// The moments affirmations go out: `count` a day, evenly spaced from the start time to the
    /// end time, for as many days as fit in the budget. An end at or before the start runs past
    /// midnight.
    static func fireDates(plan: ReminderPlan, now: Date = .now, calendar: Calendar = .current) -> [Date] {
        let count = min(max(plan.count, ReminderPlan.countRange.lowerBound), ReminderPlan.countRange.upperBound)
        let days = max(1, min(14, budget / count))
        let step = count > 1 ? Double(plan.windowMinutes) / Double(count - 1) : 0
        var dates: [Date] = []
        // Start a day back so a window that runs past midnight is not lost on the first night.
        for dayOffset in -1..<days {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: calendar.startOfDay(for: now)) else { continue }
            for slot in 0..<count {
                let minutes = Double(plan.start) + step * Double(slot)
                let date = day.addingTimeInterval(minutes * 60)
                if date > now.addingTimeInterval(30) { dates.append(date) }
            }
        }
        return Array(dates.sorted().prefix(budget))
    }

    static func cancelAffirmations() async {
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
    }

    /// One notification a day before the free trial ends. Asks for permission if it can.
    @discardableResult
    static func scheduleTrialEnding(start: Date, trialDays: Int) async -> Bool {
        guard await requestPermission() == .granted else { return false }
        cancelTrialEnding()
        let fire = start.addingTimeInterval(Double(max(trialDays - 1, 0)) * 86_400)
        let interval = fire.timeIntervalSinceNow
        guard interval > 1 else { return false }
        let content = UNMutableNotificationContent()
        content.title = "Your free trial ends tomorrow"
        content.body = "Keep \(AppConfig.name) Premium, or cancel in Settings before it renews."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        do {
            try await center.add(UNNotificationRequest(identifier: trialID, content: content, trigger: trigger))
            return true
        } catch {
            return false
        }
    }

    static func cancelTrialEnding() {
        center.removePendingNotificationRequests(withIdentifiers: [trialID])
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    static func pendingCount() async -> Int {
        await center.pendingNotificationRequests().count
    }
}
