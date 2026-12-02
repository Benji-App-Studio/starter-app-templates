import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus the onboarding answers.
/// Feature data never goes here; it lives in SwiftData.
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
    /// The habit, rates and currency once the person has changed them in Settings. Until then the
    /// profile is computed from the onboarding answers.
    private(set) var storedProfile: QuitProfile? {
        didSet { defaults.set(storedProfile.flatMap { try? JSONEncoder().encode($0) }, forKey: Keys.profile) }
    }

    /// What the counter counts and at which rates.
    var profile: QuitProfile { storedProfile ?? QuitProfile(answers: answers) }

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled ? .app : .paywall
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        storedProfile = defaults.data(forKey: Keys.profile).flatMap { try? JSONDecoder().decode(QuitProfile.self, from: $0) }
    }

    func answer(_ questionID: String) -> String? {
        answers[questionID]
    }

    /// Changes the profile and keeps the change.
    func updateProfile(_ change: (inout QuitProfile) -> Void) {
        var next = profile
        change(&next)
        storedProfile = next
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        storedProfile = nil
        answers = [:]
        entitled = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let profile = "quit.profile"
    }
}
