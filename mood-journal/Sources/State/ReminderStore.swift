import Observation
import UserNotifications

/// The optional daily reminder: one local notification at a chosen hour. Off until the person turns
/// it on in Settings; permission is asked at that moment, never on first launch.
@Observable
final class ReminderStore {
    private(set) var isEnabled: Bool { didSet { defaults.set(isEnabled, forKey: Keys.enabled) } }
    /// Nil until the person picks an hour; until then the onboarding answer decides.
    private(set) var chosenHour: Int? { didSet { defaults.set(chosenHour, forKey: Keys.hour) } }

    private let defaults: UserDefaults
    private let center = UNUserNotificationCenter.current()
    private static let identifier = "daily-check-in"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        isEnabled = defaults.bool(forKey: Keys.enabled)
        chosenHour = defaults.object(forKey: Keys.hour) as? Int
    }

    /// The hour in use: the one picked in Settings, or the onboarding answer's hour.
    func hour(answer: String?) -> Int {
        chosenHour ?? JournalConfig.defaultReminderHour(forAnswer: answer)
    }

    /// Asks for permission if needed, then schedules the reminder. False when permission was refused.
    func enable(hour: Int) async -> Bool {
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return false }
        await schedule(hour: hour)
        chosenHour = hour
        isEnabled = true
        return true
    }

    func disable() {
        center.removePendingNotificationRequests(withIdentifiers: [Self.identifier])
        isEnabled = false
    }

    /// Saves the hour; reschedules only when the reminder is on.
    func setHour(_ hour: Int) async {
        chosenHour = hour
        if isEnabled {
            await schedule(hour: hour)
        }
    }

    private func schedule(hour: Int) async {
        center.removePendingNotificationRequests(withIdentifiers: [Self.identifier])
        let content = UNMutableNotificationContent()
        content.title = JournalConfig.reminderTitle
        content.body = JournalConfig.reminderBody
        let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: hour, minute: 0), repeats: true)
        let request = UNNotificationRequest(identifier: Self.identifier, content: content, trigger: trigger)
        try? await center.add(request)
    }

    private enum Keys {
        static let enabled = "reminder.enabled"
        static let hour = "reminder.hour"
    }
}
