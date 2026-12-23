import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus onboarding answers and preferences.
/// Decks, cards and reviews live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding question id.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// The paywall after onboarding is soft: closing it once lets the person into the free app.
    var paywallSeen: Bool { didSet { defaults.set(paywallSeen, forKey: Keys.paywallSeen) } }
    var dailyGoal: Int { didSet { defaults.set(dailyGoal, forKey: Keys.dailyGoal) } }
    var remindersOn: Bool { didSet { defaults.set(remindersOn, forKey: Keys.remindersOn) } }
    /// Minutes after midnight.
    var reminderMinutes: Int { didSet { defaults.set(reminderMinutes, forKey: Keys.reminderMinutes) } }
    var hapticsOn: Bool { didSet { defaults.set(hapticsOn, forKey: Keys.hapticsOn) } }
    var bannerDismissed: Bool { didSet { defaults.set(bannerDismissed, forKey: Keys.bannerDismissed) } }
    var foldersTipDismissed: Bool { didSet { defaults.set(foldersTipDismissed, forKey: Keys.foldersTip) } }
    /// Start of the last day the streak celebration was shown.
    var lastCelebration: Date? { didSet { defaults.set(lastCelebration, forKey: Keys.lastCelebration) } }
    var sessionsCompleted: Int { didSet { defaults.set(sessionsCompleted, forKey: Keys.sessions) } }

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled || paywallSeen ? .app : .paywall
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [Keys.dailyGoal: 20, Keys.reminderMinutes: 19 * 60, Keys.hapticsOn: true])
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        paywallSeen = defaults.bool(forKey: Keys.paywallSeen)
        dailyGoal = defaults.integer(forKey: Keys.dailyGoal)
        remindersOn = defaults.bool(forKey: Keys.remindersOn)
        reminderMinutes = defaults.integer(forKey: Keys.reminderMinutes)
        hapticsOn = defaults.bool(forKey: Keys.hapticsOn)
        bannerDismissed = defaults.bool(forKey: Keys.bannerDismissed)
        foldersTipDismissed = defaults.bool(forKey: Keys.foldersTip)
        lastCelebration = defaults.object(forKey: Keys.lastCelebration) as? Date
        sessionsCompleted = defaults.integer(forKey: Keys.sessions)
    }

    func answer(_ questionID: String) -> String? {
        answers[questionID]
    }

    var reminderTime: Date {
        get { Calendar.current.startOfDay(for: .now).addingTimeInterval(Double(reminderMinutes) * 60) }
        set {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            reminderMinutes = (parts.hour ?? 19) * 60 + (parts.minute ?? 0)
        }
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        answers = [:]
        entitled = false
        paywallSeen = false
        bannerDismissed = false
        foldersTipDismissed = false
        lastCelebration = nil
        sessionsCompleted = 0
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let paywallSeen = "app.paywallSeen"
        static let dailyGoal = "app.dailyGoal"
        static let remindersOn = "app.remindersOn"
        static let reminderMinutes = "app.reminderMinutes"
        static let hapticsOn = "app.hapticsOn"
        static let bannerDismissed = "app.bannerDismissed"
        static let foldersTip = "app.foldersTipDismissed"
        static let lastCelebration = "app.lastCelebration"
        static let sessions = "app.sessionsCompleted"
    }
}
