import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers, and the daily target
/// when the person set it by hand. Food logs never go here; they live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding question id (`goal`, `activity`).
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// Daily calorie target set in Settings. Nil means "use the one suggested by the answers".
    var calorieTarget: Int? {
        didSet {
            if let calorieTarget {
                defaults.set(calorieTarget, forKey: Keys.calorieTarget)
            } else {
                defaults.removeObject(forKey: Keys.calorieTarget)
            }
        }
    }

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
        calorieTarget = defaults.object(forKey: Keys.calorieTarget) as? Int
    }

    func answer(_ questionID: String) -> String? {
        answers[questionID]
    }

    /// The target the answers suggest.
    var suggestedTarget: Int { TargetMath.suggestedTarget(answers: answers) }
    /// The target in use: the one set by hand, or the suggested one.
    var dailyTarget: Int { calorieTarget ?? suggestedTarget }
    var isCustomTarget: Bool { calorieTarget != nil }
    var macroTargets: Macros { TargetMath.macroTargets(calories: dailyTarget) }

    /// Override the suggested target (kept in range and on the 50 kcal step), or nil to go back to it.
    func setDailyTarget(_ target: Int?) {
        calorieTarget = target.map(TargetMath.clamp)
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        answers = [:]
        calorieTarget = nil
        entitled = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let calorieTarget = "app.calorieTarget"
    }
}
