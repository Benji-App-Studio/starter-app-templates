import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers, the training preferences
/// and the game layer (coins, claimed quests). Routines, workouts, meals and body weight never go here;
/// they live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, welcome, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by `ProfileKey`. Read them typed through `profile`.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// True once the user closed the onboarding paywall with its X. The paywall is soft.
    var paywallClosed: Bool { didSet { defaults.set(paywallClosed, forKey: Keys.paywallClosed) } }
    /// True once the welcome pages after the paywall (Pro tour, "Welcome, name", first 30 days) were seen.
    var welcomeDone: Bool { didSet { defaults.set(welcomeDone, forKey: Keys.welcomeDone) } }
    /// Dark is the brand's default look.
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var units: WeightUnit { didSet { defaults.set(units.rawValue, forKey: Keys.units) } }
    /// Rest timer length started after each checked set.
    var restSeconds: Int { didSet { defaults.set(restSeconds, forKey: Keys.restSeconds) } }
    /// Sessions a week chosen in Settings; 0 means "use the onboarding answer".
    var weeklyGoalOverride: Int { didSet { defaults.set(weeklyGoalOverride, forKey: Keys.weeklyGoal) } }
    /// True once the starter routines for the experience answer were written.
    var routinesSeeded: Bool { didSet { defaults.set(routinesSeeded, forKey: Keys.routinesSeeded) } }
    /// Coins earned from claimed quests.
    var coins: Int { didSet { defaults.set(coins, forKey: Keys.coins) } }
    /// XP earned from claimed quests, on top of the XP from logged workouts.
    var bonusXP: Int { didSet { defaults.set(bonusXP, forKey: Keys.bonusXP) } }
    /// Ids of claimed quests. Daily ids carry the day, weekly ids the week, so they reset on their own.
    var claimedQuests: [String] { didSet { defaults.set(claimedQuests, forKey: Keys.claimedQuests) } }
    /// Workout previews on training days, scheduled by `Reminders`.
    var remindersOn: Bool { didSet { defaults.set(remindersOn, forKey: Keys.remindersOn) } }
    /// Days before the trial ends that the reminder fires: 2 or 3.
    var trialReminderDays: Int { didSet { defaults.set(trialReminderDays, forKey: Keys.trialReminderDays) } }
    /// The Pro ring around the avatar, switched on in the Pro tour and in Profile.
    var proBorder: Bool { didSet { defaults.set(proBorder, forKey: Keys.proBorder) } }

    /// Bumped before workouts are deleted in bulk, so open screens pop first. Not persisted.
    var dataGeneration = 0

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        if !entitled && !paywallClosed { return .paywall }
        return welcomeDone ? .app : .welcome
    }

    var profile: Profile { Profile(answers: answers) }

    /// Sessions a week on the plan: the Settings choice, else the onboarding answer.
    var weeklyGoal: Int {
        get { weeklyGoalOverride > 0 ? weeklyGoalOverride : profile.daysPerWeek }
        set { weeklyGoalOverride = newValue }
    }

    var starterPlan: StarterPlan {
        StarterPlans.plan(forExperience: answer(ProfileKey.experience))
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallClosed = defaults.bool(forKey: Keys.paywallClosed)
        welcomeDone = defaults.bool(forKey: Keys.welcomeDone)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .dark
        units = WeightUnit(rawValue: defaults.string(forKey: Keys.units) ?? "") ?? .kg
        let rest = defaults.integer(forKey: Keys.restSeconds)
        restSeconds = rest > 0 ? rest : TrainingOptions.defaultRestSeconds
        weeklyGoalOverride = defaults.integer(forKey: Keys.weeklyGoal)
        routinesSeeded = defaults.bool(forKey: Keys.routinesSeeded)
        coins = defaults.integer(forKey: Keys.coins)
        bonusXP = defaults.integer(forKey: Keys.bonusXP)
        claimedQuests = defaults.stringArray(forKey: Keys.claimedQuests) ?? []
        remindersOn = defaults.bool(forKey: Keys.remindersOn)
        let trial = defaults.integer(forKey: Keys.trialReminderDays)
        trialReminderDays = trial > 0 ? trial : 2
        proBorder = defaults.bool(forKey: Keys.proBorder)
    }

    func answer(_ key: String) -> String? {
        answers[key]
    }

    func setAnswer(_ value: String?, for key: String) {
        answers[key] = value
    }

    func isClaimed(_ questID: String) -> Bool {
        claimedQuests.contains(questID)
    }

    /// Pays a quest out once.
    func claim(_ questID: String, coins reward: Int, xp: Int) {
        guard !isClaimed(questID) else { return }
        claimedQuests.append(questID)
        coins += reward
        bonusXP += xp
    }

    /// Back to first launch. Used by "Reset app" in Settings.
    func reset() {
        answers = [:]
        entitled = false
        paywallClosed = false
        welcomeDone = false
        units = .kg
        restSeconds = TrainingOptions.defaultRestSeconds
        weeklyGoalOverride = 0
        routinesSeeded = false
        coins = 0
        bonusXP = 0
        claimedQuests = []
        remindersOn = false
        trialReminderDays = 2
        proBorder = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let paywallClosed = "app.paywallClosed"
        static let welcomeDone = "app.welcomeDone"
        static let appearance = "app.appearance"
        static let units = "app.units"
        static let restSeconds = "app.restSeconds"
        static let weeklyGoal = "app.weeklyGoal"
        static let routinesSeeded = "app.routinesSeeded"
        static let coins = "app.coins"
        static let bonusXP = "app.bonusXP"
        static let claimedQuests = "app.claimedQuests"
        static let remindersOn = "app.remindersOn"
        static let trialReminderDays = "app.trialReminderDays"
        static let proBorder = "app.proBorder"
    }
}
