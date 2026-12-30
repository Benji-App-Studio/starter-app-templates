import Observation
import UserNotifications

/// The two local notifications: the optional daily check-in reminder, and the one-off reminder before
/// a free trial ends. The system prompt is never shown cold: onboarding's notification step and the
/// trial question explain first, and only their buttons call `requestAccess()`.
@Observable
final class ReminderStore {
    private(set) var isEnabled: Bool { didSet { defaults.set(isEnabled, forKey: Keys.enabled) } }
    private(set) var hour: Int { didSet { defaults.set(hour, forKey: Keys.hour) } }
    /// On here and allowed by iOS: what the switch shows.
    var isActive: Bool { isEnabled && access != .denied }
    /// The date the trial reminder is set for, when one is pending.
    private(set) var trialReminder: Date? { didSet { defaults.set(trialReminder, forKey: Keys.trial) } }
    /// Refreshed with `refreshAccess()` when Settings appears and when the app comes back from iOS Settings.
    private(set) var access = ReminderAccess.notAsked

    private let defaults: UserDefaults
    private let center = UNUserNotificationCenter.current()
    /// The last daily change. The next one waits for it, so quick taps cannot finish out of order.
    private var dailyWork: Task<Bool, Never>?
    private static let dailyID = "daily-check-in"
    private static let trialID = "trial-ending"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        isEnabled = defaults.bool(forKey: Keys.enabled)
        hour = defaults.object(forKey: Keys.hour) as? Int ?? ReminderConfig.defaultHour
        trialReminder = defaults.object(forKey: Keys.trial) as? Date
    }

    /// The day the trial reminder falls on for a trial that starts on `start`.
    static func trialReminderDate(trialDays: Int, from start: Date = .now) -> Date {
        DayMath.add(days: max(trialDays - OnboardingConfig.reminderDaysBefore, 0), to: start)
    }

    /// Reads where permission stands without asking.
    func refreshAccess() async {
        access = switch await center.notificationSettings().authorizationStatus {
        case .notDetermined: .notAsked
        case .denied: .denied
        default: .allowed
        }
    }

    /// Shows the system prompt the first time; afterwards returns the current answer.
    func requestAccess() async -> Bool {
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        await refreshAccess()
        return granted
    }

    /// Schedules the daily reminder at `hour` and turns it on. False when iOS would not take it.
    func turnOn(hour: Int) async -> Bool {
        await inOrder {
            guard await self.scheduleDaily(hour: hour) else { return false }
            self.hour = hour
            self.isEnabled = true
            return true
        }
    }

    func disable() async {
        _ = await inOrder {
            self.center.removePendingNotificationRequests(withIdentifiers: [Self.dailyID])
            self.isEnabled = false
            return true
        }
    }

    /// Saves the hour and reschedules when the reminder is on. False when rescheduling failed.
    func setHour(_ hour: Int) async -> Bool {
        self.hour = hour
        return await inOrder {
            guard self.isEnabled else { return true }
            return await self.scheduleDaily(hour: self.hour)
        }
    }

    /// Schedules the one-off reminder on `date` at the trial hour. False when iOS would not take it.
    func scheduleTrialReminder(on date: Date) async -> Bool {
        center.removePendingNotificationRequests(withIdentifiers: [Self.trialID])
        let content = UNMutableNotificationContent()
        content.title = ReminderConfig.trialTitle
        content.body = ReminderConfig.trialBody
        var components = DayMath.calendar.dateComponents([.year, .month, .day], from: date)
        components.hour = ReminderConfig.trialHour
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        do {
            try await center.add(UNNotificationRequest(identifier: Self.trialID, content: content, trigger: trigger))
            trialReminder = date
            return true
        } catch {
            return false
        }
    }

    /// Clears both notifications. Used by Delete all data.
    func reset() {
        dailyWork?.cancel()
        dailyWork = nil
        center.removePendingNotificationRequests(withIdentifiers: [Self.dailyID, Self.trialID])
        isEnabled = false
        hour = ReminderConfig.defaultHour
        trialReminder = nil
    }

    private func inOrder(_ change: @escaping () async -> Bool) async -> Bool {
        let last = dailyWork
        let next = Task {
            _ = await last?.value
            return await change()
        }
        dailyWork = next
        return await next.value
    }

    private func scheduleDaily(hour: Int) async -> Bool {
        center.removePendingNotificationRequests(withIdentifiers: [Self.dailyID])
        let content = UNMutableNotificationContent()
        content.title = ReminderConfig.dailyTitle
        content.body = ReminderConfig.dailyBody
        let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: hour, minute: 0), repeats: true)
        do {
            try await center.add(UNNotificationRequest(identifier: Self.dailyID, content: content, trigger: trigger))
            return true
        } catch {
            return false
        }
    }

    private enum Keys {
        static let enabled = "reminder.enabled"
        static let hour = "reminder.hour"
        static let trial = "reminder.trial"
    }
}
