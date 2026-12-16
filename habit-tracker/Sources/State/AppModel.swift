import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus onboarding answers, the profile name and
/// first-run flags. Habits, check-ins and moods never go here; they live in SwiftData.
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
    /// Habit reminders are scheduled only while this is on. Turned on through `ReminderSetup`.
    var remindersEnabled: Bool { didSet { defaults.set(remindersEnabled, forKey: Keys.remindersEnabled) } }
    /// The name on the Me tab.
    var profileName: String { didSet { defaults.set(profileName, forKey: Keys.profileName) } }
    /// Set once the Home tip pointing at + has been dismissed or a habit was added.
    var tipDone: Bool { didSet { defaults.set(tipDone, forKey: Keys.tipDone) } }
    /// Set once the Home coach marks have been read or dismissed.
    var coachDone: Bool { didSet { defaults.set(coachDone, forKey: Keys.coachDone) } }
    /// Kept for `ReminderSetup`: a deliberate "off" retires the reminder nudge.
    var reminderNudgeDismissed: Bool { didSet { defaults.set(reminderNudgeDismissed, forKey: Keys.reminderNudgeDismissed) } }

    /// Set by any screen that hits a Pro limit; RootView shows the paywall as a sheet. Not persisted.
    var paywallRequest = false
    /// Bumped before data is deleted in bulk, so open habit screens close first. Not persisted.
    var dataGeneration = 0
    /// Bumped when a mood is saved. The picker closes in the same moment, so RootView plays its
    /// success haptic. Not persisted.
    var moodsLogged = 0
    /// True while a habit page is pushed over Home; the tab bar steps aside, as in the original.
    var pageOpen = false
    /// Screens whose chart has already filled in this launch. Not persisted, not observed.
    @ObservationIgnored var filledIn: Set<FillInScreen> = []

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
        coachDone = defaults.bool(forKey: Keys.coachDone)
        reminderNudgeDismissed = defaults.bool(forKey: Keys.reminderNudgeDismissed)
    }

    /// True when the free tier allows one more active habit.
    func canAddHabit(activeCount: Int) -> Bool {
        entitled || activeCount < PaywallConfig.freeHabitLimit
    }

    /// Opens the paywall sheet unless already entitled. Returns true when the feature may proceed.
    func requirePro() -> Bool {
        if entitled { return true }
        paywallRequest = true
        return false
    }

    /// Back to first launch. Used by "Reset app" in Settings.
    func reset() {
        answers = [:]
        entitled = false
        paywallSeen = false
        remindersEnabled = false
        profileName = ""
        tipDone = false
        coachDone = false
        reminderNudgeDismissed = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let paywallSeen = "app.paywallSeen"
        static let appearance = "app.appearance"
        static let remindersEnabled = "app.remindersEnabled"
        static let profileName = "app.profileName"
        static let tipDone = "app.tipDone"
        static let coachDone = "app.coachDone"
        static let reminderNudgeDismissed = "app.reminderNudgeDismissed"
    }
}
