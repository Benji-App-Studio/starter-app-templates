import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus the onboarding answers, the app-wide
/// reminders switch and two first-run flags. Habits and check-ins never go here; they live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding question id: `focus` and `checkin`.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// Habit reminders are scheduled only while this is on. Turned on through `ReminderSetup`, which
    /// shows the app's own pre-prompt before the system one; never at launch.
    var remindersEnabled: Bool { didSet { defaults.set(remindersEnabled, forKey: Keys.remindersEnabled) } }
    /// Set by the first check-off; until then Today shows a one-line "press and hold" hint.
    var holdLearned: Bool { didSet { defaults.set(holdLearned, forKey: Keys.holdLearned) } }
    /// Set when the person hides the "turn on reminders" card on Today.
    var reminderNudgeDismissed: Bool { didSet { defaults.set(reminderNudgeDismissed, forKey: Keys.reminderNudgeDismissed) } }

    /// Bumped before habits are deleted in bulk, so the tabs pop any open habit first. Not persisted.
    var dataGeneration = 0

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled ? .app : .paywall
    }

    /// The check-in picked in onboarding (or later in Settings): the reminder time new habits start with.
    var checkin: CheckinTime {
        HabitStarters.checkin(answer("checkin"))
    }

    /// The check-in id, editable from Settings. Stored in `answers` like the onboarding answer.
    var checkinID: String {
        get { checkin.id }
        set { answers["checkin"] = newValue }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        remindersEnabled = defaults.bool(forKey: Keys.remindersEnabled)
        holdLearned = defaults.bool(forKey: Keys.holdLearned)
        reminderNudgeDismissed = defaults.bool(forKey: Keys.reminderNudgeDismissed)
    }

    func answer(_ questionID: String) -> String? {
        answers[questionID]
    }

    /// Back to first launch. Used by "Reset app" in Settings.
    func reset() {
        answers = [:]
        entitled = false
        remindersEnabled = false
        holdLearned = false
        reminderNudgeDismissed = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let remindersEnabled = "app.remindersEnabled"
        static let holdLearned = "app.holdLearned"
        static let reminderNudgeDismissed = "app.reminderNudgeDismissed"
    }
}
