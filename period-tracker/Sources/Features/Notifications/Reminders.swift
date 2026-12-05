import Foundation
import UserNotifications

/// The three local reminders: the period is coming, the fertile window starts, and a daily nudge to
/// log. All are off until switched on and are rebuilt from scratch whenever period days or the
/// settings change, so they always follow the latest prediction.
enum Reminders {
    private static let periodID = "period-coming"
    private static let fertileID = "fertile-window"
    private static let dailyID = "daily-log"
    private static let morningHour = 9
    private static var center: UNUserNotificationCenter { .current() }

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
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        return granted ? .granted : .denied
    }

    struct Settings: Equatable {
        var period: Bool
        var leadDays: Int
        var fertile: Bool
        var daily: Bool
        var dailyHour: Int
        var showsFertility: Bool
    }

    /// Replaces every pending reminder with ones built from `math` and `settings`.
    static func reschedule(math: CycleMath, settings: Settings) async {
        cancelAll()
        guard await currentPermission() == .granted else { return }

        if settings.period, let start = math.nextStart {
            let fireDay = DayKey.add(-settings.leadDays, to: start)
            let body = settings.leadDays == 1
                ? "Your period is expected to start tomorrow."
                : "Your period is expected to start in \(settings.leadDays) days."
            await add(id: periodID, title: "Period is coming", body: body, day: fireDay, hour: morningHour)
        }
        if settings.fertile, settings.showsFertility, let window = math.nextFertileWindow {
            await add(id: fertileID, title: "Fertile window starts today",
                      body: "Your most fertile days run until \(window.upperBound.formatted(.dateTime.month(.abbreviated).day())).",
                      day: window.lowerBound, hour: morningHour)
        }
        if settings.daily {
            let content = UNMutableNotificationContent()
            content.title = "How are you feeling today?"
            content.body = "Take ten seconds to log your symptoms and mood."
            content.sound = .default
            var components = DateComponents()
            components.hour = settings.dailyHour
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            try? await center.add(UNNotificationRequest(identifier: dailyID, content: content, trigger: trigger))
        }
    }

    static func cancelAll() {
        center.removePendingNotificationRequests(withIdentifiers: [periodID, fertileID, dailyID])
    }

    private static func add(id: String, title: String, body: String, day: Date, hour: Int) async {
        guard let date = DayKey.calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day), date > .now else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let components = DayKey.calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
