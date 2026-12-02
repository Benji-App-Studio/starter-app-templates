import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers and the training
/// preferences. Routines, workouts and sets never go here; they live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding question id: `experience` and `daysPerWeek`.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// Dark is the brand's default look: lifters log under gym lighting.
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var units: WeightUnit { didSet { defaults.set(units.rawValue, forKey: Keys.units) } }
    /// Rest timer length started after each checked set.
    var restSeconds: Int { didSet { defaults.set(restSeconds, forKey: Keys.restSeconds) } }
    /// Sessions a week chosen in Settings; 0 means "use the onboarding answer".
    var weeklyGoalOverride: Int { didSet { defaults.set(weeklyGoalOverride, forKey: Keys.weeklyGoal) } }
    /// True once the starter routines for the experience answer were written.
    var routinesSeeded: Bool { didSet { defaults.set(routinesSeeded, forKey: Keys.routinesSeeded) } }

    /// Bumped before workouts are deleted in bulk, so open screens pop first. Not persisted.
    var dataGeneration = 0

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled ? .app : .paywall
    }

    /// Sessions a week on the week ring: the Settings choice, else the onboarding answer.
    var weeklyGoal: Int {
        get { weeklyGoalOverride > 0 ? weeklyGoalOverride : Self.goal(fromAnswer: answer(OnboardingConfig.daysID)) }
        set { weeklyGoalOverride = newValue }
    }

    var starterPlan: StarterPlan {
        StarterPlans.plan(forExperience: answer(OnboardingConfig.experienceID))
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .dark
        units = WeightUnit(rawValue: defaults.string(forKey: Keys.units) ?? "") ?? .kg
        let rest = defaults.integer(forKey: Keys.restSeconds)
        restSeconds = rest > 0 ? rest : TrainingOptions.defaultRestSeconds
        weeklyGoalOverride = defaults.integer(forKey: Keys.weeklyGoal)
        routinesSeeded = defaults.bool(forKey: Keys.routinesSeeded)
    }

    func answer(_ questionID: String) -> String? {
        answers[questionID]
    }

    /// The days answer is the number as text ("2"…"5").
    static func goal(fromAnswer answer: String?) -> Int {
        guard let answer, let days = Int(answer), (1...7).contains(days) else { return TrainingOptions.defaultWeeklyGoal }
        return days
    }

    /// Back to first launch. Used by "Reset app" in Settings.
    func reset() {
        answers = [:]
        entitled = false
        units = .kg
        restSeconds = TrainingOptions.defaultRestSeconds
        weeklyGoalOverride = 0
        routinesSeeded = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let units = "app.units"
        static let restSeconds = "app.restSeconds"
        static let weeklyGoal = "app.weeklyGoal"
        static let routinesSeeded = "app.routinesSeeded"
    }
}
