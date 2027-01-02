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
    var entitled: Bool {
        didSet {
            defaults.set(entitled, forKey: Keys.entitled)
            // When Pro ends one day, the free app stays open.
            if entitled { paywallDismissed = true }
        }
    }
    /// The paywall is soft: once closed it does not come back on launch.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// The app color; every tinted control follows it.
    var themeColor: TaskColor { didSet { defaults.set(themeColor.rawValue, forKey: Keys.themeColor) } }
    /// 1 is Sunday, 2 is Monday.
    var firstWeekday: Int { didSet { defaults.set(firstWeekday, forKey: Keys.firstWeekday) } }
    /// The device-wide switch under Settings > Alerts.
    var alertsEnabled: Bool { didSet { defaults.set(alertsEnabled, forKey: Keys.alertsEnabled) } }
    /// Alerts a new task starts with.
    var defaultAlerts: [TaskAlert] {
        didSet { defaults.set(try? JSONEncoder().encode(defaultAlerts), forKey: Keys.defaultAlerts) }
    }
    /// The two ends of the line. Past 1440 is after midnight.
    var wakeMinute: Int { didSet { defaults.set(wakeMinute, forKey: Keys.wakeMinute) } }
    var bedMinute: Int { didSet { defaults.set(bedMinute, forKey: Keys.bedMinute) } }
    /// How many planned minutes a good day holds. Above it the line says it is full.
    var dayLimit: Int { didSet { defaults.set(dayLimit, forKey: Keys.dayLimit) } }
    /// The last day on which the things left over from before were sorted or put aside.
    var leftoversSeen: String { didSet { defaults.set(leftoversSeen, forKey: Keys.leftoversSeen) } }
    /// A local reminder the day before the free trial ends, switched on the Pro welcome screen.
    var trialReminder: Bool { didSet { defaults.set(trialReminder, forKey: Keys.trialReminder) } }

    /// The present, renewed every minute, on return and when the day or the time zone changes.
    private(set) var now: Date = .now
    /// The planning day of now. After midnight it is still yesterday until bedtime.
    private(set) var today: Date

    /// Navigation inside the app. Not persisted.
    var tab: AppTab = .line
    var selectedDay: Date
    /// The thing that is open on its own page.
    var opened: ThingRoute?
    var editor: EditorTarget?
    /// Opens the plans over the editor or Settings, and says what was tapped.
    var paywall: PaywallReason?
    /// Something new or moved that still has to drop onto the line.
    var arriving: UUID?
    var message: Message?
    /// Set just before a purchase from the paywall so a new Pro sees the welcome screen once.
    var showsProWelcome = false
    /// The plan that was just bought, so the welcome page says the right thing about a trial.
    var purchased: Plan?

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
        dayLimit = defaults.object(forKey: Keys.dayLimit) as? Int ?? 6 * 60
        leftoversSeen = defaults.string(forKey: Keys.leftoversSeen) ?? ""
        let day = PlanDay.current(at: .now, bed: defaults.object(forKey: Keys.bedMinute) as? Int ?? 23 * 60)
        today = day
        selectedDay = day
    }

    /// Reads the clock. When a new day has begun, a page that showed the old today moves with it.
    func tick(_ date: Date = .now) {
        now = date
        let day = PlanDay.current(at: date, bed: bedMinute)
        guard day != today else { return }
        if selectedDay == today || PlanDay.start(selectedDay) != selectedDay { selectedDay = day }
        today = day
    }

    /// Minutes of now on the line of today.
    var nowMinute: Int { PlanDay.minute(of: now, on: today) }

    var tint: Color { themeColor.color }

    /// Locked features open the plans and say what was asked for.
    func showPlans(_ reason: PaywallReason) {
        guard !entitled else { return }
        paywall = reason
    }

    /// Turns to the day of `task` and lets it drop onto the line.
    func show(_ task: PlannerTask, on day: Date) {
        tab = .line
        selectedDay = PlanDay.start(day)
        arriving = task.id
    }

    /// Says what just happened, with a way back.
    func say(_ text: String, undo: Undo? = nil) {
        message = Message(text: text, undo: undo)
    }

    /// Back to the first start.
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
        dayLimit = 6 * 60
        leftoversSeen = ""
        tab = .line
        opened = nil
        message = nil
        arriving = nil
        tick()
        selectedDay = today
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
        static let dayLimit = "app.dayLimit"
        static let leftoversSeen = "app.leftoversSeen"
    }
}
