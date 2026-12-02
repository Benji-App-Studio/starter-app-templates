import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers, and the two night
/// settings (default timer, fade-out). Saved mixes and nights live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    static let defaultTimerMinutes = 45
    static let defaultFadeSeconds = 60
    /// The fade-out lengths Settings cycles through.
    static let fadeOptions = [30, 60, 120, 180]

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding question id.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// Dark unless the person picks otherwise: night is this app's native state.
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// The sleep timer a new mix starts with; nil plays until stopped. Set by onboarding, changed in Settings.
    var timerMinutes: Int? {
        // 0 is stored for "off", so a missing key still means "never set".
        didSet { defaults.set(timerMinutes ?? 0, forKey: Keys.timerMinutes) }
    }
    /// How long the mix takes to fade out when the timer ends.
    var fadeSeconds: Int { didSet { defaults.set(fadeSeconds, forKey: Keys.fadeSeconds) } }
    /// The selected tab. Not persisted: the app opens on the mixer.
    var tab: AppTab = .mix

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
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .dark
        if let stored = defaults.object(forKey: Keys.timerMinutes) as? Int {
            timerMinutes = stored > 0 ? stored : nil
        } else {
            timerMinutes = Self.defaultTimerMinutes
        }
        fadeSeconds = defaults.object(forKey: Keys.fadeSeconds) as? Int ?? Self.defaultFadeSeconds
    }

    func answer(_ questionID: String) -> String? {
        answers[questionID]
    }

    /// The next fade-out length in the cycle.
    func cycleFade() {
        let index = Self.fadeOptions.firstIndex(of: fadeSeconds) ?? 0
        fadeSeconds = Self.fadeOptions[(index + 1) % Self.fadeOptions.count]
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        answers = [:]
        entitled = false
        timerMinutes = Self.defaultTimerMinutes
        fadeSeconds = Self.defaultFadeSeconds
        tab = .mix
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let timerMinutes = "app.timerMinutes"
        static let fadeSeconds = "app.fadeSeconds"
    }
}
