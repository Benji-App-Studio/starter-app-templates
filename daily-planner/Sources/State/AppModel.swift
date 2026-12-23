import Observation
import SwiftUI

/// The small persisted state the root view routes on and the settings the whole app reads.
/// Tasks live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The paywall is soft: once closed it does not come back on launch.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// The app color; every tinted control follows it.
    var themeColor: TaskColor { didSet { defaults.set(themeColor.rawValue, forKey: Keys.themeColor) } }
    /// 1 is Sunday, 2 is Monday.
    var firstWeekday: Int { didSet { defaults.set(firstWeekday, forKey: Keys.firstWeekday) } }
    /// The device-wide switch under Settings > Notifications & Alerts.
    var alertsEnabled: Bool { didSet { defaults.set(alertsEnabled, forKey: Keys.alertsEnabled) } }
    /// Alerts a new task starts with.
    var defaultAlerts: [TaskAlert] {
        didSet { defaults.set(try? JSONEncoder().encode(defaultAlerts), forKey: Keys.defaultAlerts) }
    }
    /// From onboarding; used by the Rise and Shine / Wind Down tasks.
    var wakeMinute: Int { didSet { defaults.set(wakeMinute, forKey: Keys.wakeMinute) } }
    var bedMinute: Int { didSet { defaults.set(bedMinute, forKey: Keys.bedMinute) } }
    /// A local reminder the day before the free trial ends, switched on the Pro welcome screen.
    var trialReminder: Bool { didSet { defaults.set(trialReminder, forKey: Keys.trialReminder) } }

    /// Navigation inside the app. Not persisted.
    var tab: AppTab = .timeline
    var selectedDay: Date = PlanDay.today
    var editor: EditorTarget?
    var showsPaywall = false
    /// Set just before a purchase from the paywall so a new Pro sees the welcome screen once.
    var showsProWelcome = false
    /// The plan bought from the paywall, so the welcome screen can talk about the trial.
    var purchasedPlan: PlanID?

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        if showsProWelcome { return .paywall }
        return entitled || paywallDismissed ? .app : .paywall
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        themeColor = TaskColor(rawValue: defaults.string(forKey: Keys.themeColor) ?? "") ?? .indigo
        let weekday = defaults.integer(forKey: Keys.firstWeekday)
        firstWeekday = weekday == 0 ? Calendar.current.firstWeekday : weekday
        alertsEnabled = defaults.object(forKey: Keys.alertsEnabled) as? Bool ?? true
        defaultAlerts = (defaults.data(forKey: Keys.defaultAlerts))
            .flatMap { try? JSONDecoder().decode([TaskAlert].self, from: $0) } ?? [.atStart]
        wakeMinute = defaults.object(forKey: Keys.wakeMinute) as? Int ?? 7 * 60
        bedMinute = defaults.object(forKey: Keys.bedMinute) as? Int ?? 23 * 60
        trialReminder = defaults.bool(forKey: Keys.trialReminder)
    }

    var tint: Color { themeColor.color }

    /// Opens the task sheet. From the "+" button it starts at the next quarter hour of the shown day.
    func newTask(day: Date? = nil, start: Int? = nil) {
        editor = .new(day: day ?? selectedDay, start: start)
    }

    /// Locked features open the plans as a sheet.
    func presentPaywall() {
        guard !entitled else { return }
        showsPaywall = true
    }

    /// Back to first launch. Used by Reset App and the development row in Settings.
    func reset() {
        entitled = false
        paywallDismissed = false
        showsProWelcome = false
        themeColor = .indigo
        appearance = .system
        alertsEnabled = true
        defaultAlerts = [.atStart]
        wakeMinute = 7 * 60
        bedMinute = 23 * 60
        trialReminder = false
        tab = .timeline
        selectedDay = PlanDay.today
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let entitled = "app.entitled"
        static let paywallDismissed = "app.paywallDismissed"
        static let appearance = "app.appearance"
        static let themeColor = "app.themeColor"
        static let firstWeekday = "app.firstWeekday"
        static let alertsEnabled = "app.alertsEnabled"
        static let defaultAlerts = "app.defaultAlerts"
        static let wakeMinute = "app.wakeMinute"
        static let bedMinute = "app.bedMinute"
        static let trialReminder = "app.trialReminder"
    }
}
