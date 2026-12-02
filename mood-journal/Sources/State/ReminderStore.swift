import Observation
import UserNotifications

/// The optional daily reminder: one local notification at a chosen hour. Off until the person turns
/// it on. The system permission prompt is never shown cold: `ReminderPermissionView` explains the
/// reminder first, and only its "Allow notifications" button calls `requestAccess()`.
@Observable
final class ReminderStore {
    private(set) var isEnabled: Bool { didSet { defaults.set(isEnabled, forKey: Keys.enabled) } }
    /// Nil until the person picks an hour; until then the onboarding answer decides.
    private(set) var chosenHour: Int? { didSet { defaults.set(chosenHour, forKey: Keys.hour) } }
    /// Refreshed with `refreshAccess()` when Settings appears and when the app comes back from iOS Settings.
    private(set) var access = ReminderAccess.notAsked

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

    /// Reads where permission stands without asking.
    func refreshAccess() async {
        access = switch await center.notificationSettings().authorizationStatus {
        case .notDetermined: .notAsked
        case .denied: .denied
        default: .allowed
        }
    }

    /// Shows the system prompt. Only the pre-prompt's "Allow notifications" calls this.
    func requestAccess() async -> Bool {
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        await refreshAccess()
        return granted
    }

    /// Schedules the reminder at `hour` and turns it on. False when iOS would not take it.
    func turnOn(hour: Int) async -> Bool {
        guard await schedule(hour: hour) else { return false }
        chosenHour = hour
        isEnabled = true
        return true
    }

    func disable() {
        center.removePendingNotificationRequests(withIdentifiers: [Self.identifier])
        isEnabled = false
    }

    /// Saves the hour and reschedules when the reminder is on. False when rescheduling failed.
    func setHour(_ hour: Int) async -> Bool {
        chosenHour = hour
        guard isEnabled else { return true }
        return await schedule(hour: hour)
    }

    private func schedule(hour: Int) async -> Bool {
        center.removePendingNotificationRequests(withIdentifiers: [Self.identifier])
        let content = UNMutableNotificationContent()
        content.title = JournalConfig.reminderTitle
        content.body = JournalConfig.reminderBody
        let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: hour, minute: 0), repeats: true)
        let request = UNNotificationRequest(identifier: Self.identifier, content: content, trigger: trigger)
        do {
            try await center.add(request)
            return true
        } catch {
            return false
        }
    }

    private enum Keys {
        static let enabled = "reminder.enabled"
        static let hour = "reminder.hour"
    }
}
