import UserNotifications

/// The training reminder: one repeating local notification per chosen weekday. Nothing leaves
/// the phone.
enum Reminders {
    private static let prefix = "training-reminder-"

    static func currentPermission() async -> NotificationPermission {
        switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: .granted
        case .denied: .denied
        default: .notAsked
        }
    }

    /// Shows the system prompt if it has not been answered yet.
    static func requestPermission() async -> NotificationPermission {
        let center = UNUserNotificationCenter.current()
        if await currentPermission() == .notAsked {
            _ = try? await center.requestAuthorization(options: [.alert, .sound])
        }
        return await currentPermission()
    }

    /// Replaces any earlier reminder with one per weekday at the given minutes after midnight.
    static func schedule(days: Set<Int>, minutes: Int) async {
        cancel()
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = RemindersConfig.title
        content.body = RemindersConfig.body
        content.sound = .default
        for day in days.sorted() {
            var when = DateComponents()
            when.weekday = day
            when.hour = minutes / 60
            when.minute = minutes % 60
            let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
            try? await center.add(UNNotificationRequest(identifier: "\(prefix)\(day)", content: content, trigger: trigger))
        }
    }

    static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: (1...7).map { "\(prefix)\($0)" })
    }
}
