import UserNotifications

/// The one local notification the app sends: a day before the free trial would turn into a paid
/// subscription. No server; the system delivers it.
enum TrialReminder {
    static let identifier = "trial.reminder"

    /// Asks for permission. Returns true when notifications are allowed.
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Schedules the reminder for one day before a trial of `trialDays` ends.
    static func schedule(trialDays: Int, appName: String) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        let content = UNMutableNotificationContent()
        content.title = "Your \(appName) trial ends tomorrow"
        content.body = "Keep every film, or cancel in Settings before then. Nothing is charged until it ends."
        content.sound = .default
        let seconds = TimeInterval(max(trialDays - 1, 1)) * 24 * 60 * 60
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }

    static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
