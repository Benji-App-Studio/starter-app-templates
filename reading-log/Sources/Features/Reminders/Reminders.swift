import UserNotifications

/// Local reading reminders: up to three slots, each ringing on its weekdays at its time. Everything
/// is scheduled on the device; nothing is sent anywhere.
enum Reminders {
    enum Permission {
        case allowed, notAsked, denied
    }

    static func permission() async -> Permission {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral: return .allowed
        case .notDetermined: return .notAsked
        default: return .denied
        }
    }

    /// Shows the system prompt the first time. Returns whether notifications are allowed.
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    /// Replaces every scheduled reminder with what the slots say.
    static func sync(_ slots: [ReminderSlot]) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard await permission() == .allowed else { return }
        for slot in slots where slot.isSet {
            for weekday in slot.weekdays {
                var parts = DateComponents()
                parts.weekday = weekday
                parts.hour = slot.hour
                parts.minute = slot.minute
                let content = UNMutableNotificationContent()
                content.title = "It's reading time!"
                content.body = "This is a friendly reminder to start a reading session."
                content.sound = .default
                let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)
                let request = UNNotificationRequest(identifier: "\(prefix)\(slot.id).\(weekday)", content: content, trigger: trigger)
                try? await center.add(request)
            }
        }
    }

    /// One alert when a session countdown runs out, in case the phone is locked by then.
    static func scheduleCountdown(after seconds: TimeInterval, bookTitle: String) async {
        cancelCountdown()
        guard seconds >= 1, await permission() == .allowed else { return }
        let content = UNMutableNotificationContent()
        content.title = "Time's up"
        content.body = "Your reading countdown for \(bookTitle) has finished."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: countdownID, content: content, trigger: trigger))
    }

    static func cancelCountdown() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [countdownID])
    }

    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    private static let prefix = "reminder."
    private static let countdownID = "session.countdown"
}
