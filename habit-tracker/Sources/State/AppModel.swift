import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus onboarding answers, the profile name and
/// first-run flags. Habits, logs and moods never go here; they live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding question id. Multi-choice answers are joined with "|".
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The paywall after onboarding is soft: once closed, the app opens and Pro features ask again.
    var paywallSeen: Bool { didSet { defaults.set(paywallSeen, forKey: Keys.paywallSeen) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// Reminders are planned only while this is on. Turned on through `ReminderSetup`.
    var remindersEnabled: Bool { didSet { defaults.set(remindersEnabled, forKey: Keys.remindersEnabled) } }
    /// The name on the You tab.
    var profileName: String { didSet { defaults.set(profileName, forKey: Keys.profileName) } }
    /// Set once the first day was printed: the hint on the first tile goes away.
    var tipDone: Bool { didSet { defaults.set(tipDone, forKey: Keys.tipDone) } }

    /// The day the app believes it is. Renewed on every return and at midnight, so no screen keeps
    /// yesterday. Not persisted.
    private(set) var today = Day.today
    /// Set by any screen that hits a Pro limit; RootView shows the price page for it. Not persisted.
    var paywallRequest: ProFeature?
    /// Raised before data is deleted in bulk, so open habit pages close first. Not persisted.
    var dataGeneration = 0
    /// A sheet that just got its last ink. Not persisted.
    var finished: FinishedSheet?
    /// The habit whose sheet stays in place while it is logged, and how many prints it had before.
    private var hold: (habit: UUID, finished: Int)?
    /// Raised when everything due today is done: Dot jumps. Not persisted.
    var cheers = 0
    /// A habit that asks for a few words now that its day is done. Not persisted.
    var memoAsk: MemoAsk?
    /// Where sheets stand on the screen, so one can move from page to page. Not persisted.
    @ObservationIgnored var places = SheetPlaces()

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled || paywallSeen ? .app : .paywall
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallSeen = defaults.bool(forKey: Keys.paywallSeen)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        remindersEnabled = defaults.bool(forKey: Keys.remindersEnabled)
        profileName = defaults.string(forKey: Keys.profileName) ?? ""
        tipDone = defaults.bool(forKey: Keys.tipDone)
    }

    /// Looks at the clock again. Returns true when a new day has begun.
    @discardableResult
    func renewToday() -> Bool {
        let now = Day.today
        guard now != today else { return false }
        today = now
        return true
    }

    func hold(_ habit: UUID, finished: Int) { hold = (habit, finished) }

    func letGo() { hold = nil }

    /// The number of prints to go on showing for a habit, or nil for what it really has.
    func held(_ habit: UUID) -> Int? { hold?.habit == habit ? hold?.finished : nil }

    /// True when the free plan allows one more active habit.
    func canAddHabit(activeCount: Int) -> Bool {
        entitled || activeCount < PaywallConfig.freeHabitLimit
    }

    /// Forgets the person: name, answers and the price page for a next one. Theme and plan stay.
    func forgetPerson() {
        answers = [:]
        profileName = ""
        remindersEnabled = false
        tipDone = false
    }

    /// Back to first launch. Used by "Reset app" in Settings.
    func reset() {
        forgetPerson()
        entitled = false
        paywallSeen = false
        appearance = .system
        onboardingDone = false
    }

    enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let paywallSeen = "app.paywallSeen"
        static let appearance = "app.appearance"
        static let remindersEnabled = "app.remindersEnabled"
        static let profileName = "app.profileName"
        static let tipDone = "app.tipDone"
    }
}
