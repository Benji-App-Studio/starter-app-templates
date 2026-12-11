import UserNotifications

/// The daily prompt reminder: one local notification a day, nothing sent anywhere.
enum Reminders {
    private static let identifier = "daily-prompt"

    /// Asks for permission the first time. Returns false when notifications are off for the app.
    static func schedule(minutes: Int) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return false }
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        let content = UNMutableNotificationContent()
        content.title = "Today's prompt"
        content.body = "\(PromptConfig.prompt()). Five minutes is plenty."
        content.sound = .default
        var time = DateComponents()
        time.hour = minutes / 60
        time.minute = minutes % 60
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
        return true
    }

    static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
