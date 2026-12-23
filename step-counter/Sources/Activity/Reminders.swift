import UserNotifications

/// The daily walking reminder, a local notification. Nothing is sent from a server.
enum Reminders {
    private static let identifier = "stridely.daily-walk"

    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    static func schedule(on: Bool, minuteOfDay: Int) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        guard on else { return }
        let content = UNMutableNotificationContent()
        content.title = "Time for a walk"
        content.body = "A few minutes now keeps today's goal in reach."
        content.sound = .default
        var components = DateComponents()
        components.hour = minuteOfDay / 60
        components.minute = minuteOfDay % 60
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }
}
