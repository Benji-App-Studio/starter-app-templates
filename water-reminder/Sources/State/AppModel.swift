import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus the goal quiz answers.
/// Feature data never goes here; drinks live in SwiftData and characters in `Rewards`.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Set when the onboarding paywall is closed with X. The paywall is soft: it shows once after
    /// onboarding, then again only from Settings or a Pro feature.
    var paywallSeen: Bool { didSet { defaults.set(paywallSeen, forKey: Keys.paywallSeen) } }
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled || paywallSeen ? .app : .paywall
    }

    var goalAnswers: GoalAnswers {
        get { GoalAnswers(answers) }
        set { answers = newValue.dictionary }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        paywallSeen = defaults.bool(forKey: Keys.paywallSeen)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        answers = [:]
        entitled = false
        paywallSeen = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let paywallSeen = "app.paywallSeen"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
    }
}
