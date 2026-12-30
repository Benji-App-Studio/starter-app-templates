import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus the onboarding answers and preferences.
/// Workout history never goes here; it lives in SwiftData.
@Observable
final class AppModel {
    /// The order of the first run: questions, then the soft paywall, then the
    /// profile and the plan being built.
    enum Stage: Hashable {
        case intro, paywall, finish, app
    }

    enum Tab: Hashable {
        case today, plans, progress, settings
    }

    // MARK: Routing

    var introDone: Bool { didSet { defaults.set(introDone, forKey: Keys.introDone) } }
    var paywallSeen: Bool { didSet { defaults.set(paywallSeen, forKey: Keys.paywallSeen) } }
    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }

    var stage: Stage {
        if !introDone { return .intro }
        if !paywallSeen && !entitled { return .paywall }
        if !onboardingDone { return .finish }
        return .app
    }

    // MARK: Answers and preferences

    var name: String { didSet { defaults.set(name, forKey: Keys.name) } }
    var goal: Goal { didSet { defaults.set(goal.rawValue, forKey: Keys.goal) } }
    var partner: Partner { didSet { defaults.set(partner.rawValue, forKey: Keys.partner) } }
    /// A new level brings its own move and rest times.
    var level: FitnessLevel {
        didSet {
            defaults.set(level.rawValue, forKey: Keys.level)
            if level != oldValue {
                ownMoveSeconds = nil
                ownRestSeconds = nil
            }
        }
    }
    /// The person's own times. Nil while the level sets them.
    private var ownMoveSeconds: Int? { didSet { defaults.set(ownMoveSeconds, forKey: Keys.moveSeconds) } }
    private var ownRestSeconds: Int? { didSet { defaults.set(ownRestSeconds, forKey: Keys.restSeconds) } }
    var limitations: Set<Limitation> {
        didSet { defaults.set(limitations.map(\.rawValue).sorted(), forKey: Keys.limitations) }
    }
    /// Calendar weekdays, 1 = Sunday.
    var workoutDays: Set<Int> { didSet { defaults.set(workoutDays.sorted(), forKey: Keys.workoutDays) } }
    var reminderOn: Bool { didSet { defaults.set(reminderOn, forKey: Keys.reminderOn) } }
    var reminderMinutes: Int { didSet { defaults.set(reminderMinutes, forKey: Keys.reminderMinutes) } }
    /// How much the partner says, and how loud, next to the phone's own volume.
    var coachLevel: CoachLevel { didSet { defaults.set(coachLevel.rawValue, forKey: Keys.coachLevel) } }
    var coachVolume: Double { didSet { defaults.set(coachVolume, forKey: Keys.coachVolume) } }
    /// On (the default): rests roll into the next move. Off: the player waits for Start before each move.
    var autoContinue: Bool { didSet { defaults.set(autoContinue, forKey: Keys.autoContinue) } }
    var healthOn: Bool { didSet { defaults.set(healthOn, forKey: Keys.healthOn) } }
    var planStart: Date { didSet { defaults.set(planStart, forKey: Keys.planStart) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// Development only: five-second moves and three-second rests, so a full workout can be checked quickly.
    var quickTimers: Bool { didSet { defaults.set(quickTimers, forKey: Keys.quickTimers) } }

    // MARK: Screen state, not persisted

    var tab: Tab = .today
    var showsPaywall = false
    var launch: WorkoutLaunch?
    /// The start of the current day. Everything about "today" reads this, so it changes at midnight.
    private(set) var today = Calendar.current.startOfDay(for: .now)

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        introDone = defaults.bool(forKey: Keys.introDone)
        paywallSeen = defaults.bool(forKey: Keys.paywallSeen)
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        entitled = defaults.bool(forKey: Keys.entitled)
        name = defaults.string(forKey: Keys.name) ?? ""
        goal = Goal(rawValue: defaults.string(forKey: Keys.goal) ?? "") ?? .getFit
        partner = Partner(rawValue: defaults.string(forKey: Keys.partner) ?? "") ?? .juno
        level = FitnessLevel(rawValue: defaults.object(forKey: Keys.level) as? Int ?? 1) ?? .intermediate
        ownMoveSeconds = defaults.object(forKey: Keys.moveSeconds) as? Int
        ownRestSeconds = defaults.object(forKey: Keys.restSeconds) as? Int
        limitations = Set((defaults.stringArray(forKey: Keys.limitations) ?? []).compactMap(Limitation.init))
        let days = defaults.array(forKey: Keys.workoutDays) as? [Int] ?? [2, 4, 6]
        workoutDays = Set(days)
        reminderOn = defaults.bool(forKey: Keys.reminderOn)
        reminderMinutes = defaults.object(forKey: Keys.reminderMinutes) as? Int ?? 18 * 60
        coachLevel = CoachLevel(rawValue: defaults.string(forKey: Keys.coachLevel) ?? "") ?? .full
        coachVolume = defaults.object(forKey: Keys.coachVolume) as? Double ?? 1
        autoContinue = defaults.object(forKey: Keys.autoContinue) as? Bool ?? true
        healthOn = defaults.bool(forKey: Keys.healthOn)
        planStart = defaults.object(forKey: Keys.planStart) as? Date ?? Calendar.current.startOfDay(for: .now)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        quickTimers = defaults.bool(forKey: Keys.quickTimers)
    }

    /// Rounds a workout starts with: the level's default with Pro, one round on the free tier.
    var startingRounds: Int { entitled ? level.defaultRounds : 1 }

    /// The words with your name after them, or alone when you gave no name.
    func addressing(_ words: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? words : "\(words), \(trimmed)"
    }

    /// Call when the app comes back or the day changes, so no screen keeps showing yesterday.
    func refreshToday() {
        let now = Calendar.current.startOfDay(for: .now)
        if now != today { today = now }
    }

    var timing: WorkoutTiming {
        #if DEBUG
        if quickTimers { return .quick }
        #endif
        return WorkoutTiming(work: moveSeconds, rest: restSeconds)
    }

    /// How long a move lasts: your own time, or the level's.
    var moveSeconds: Int {
        get { ownMoveSeconds ?? level.workSeconds }
        set { ownMoveSeconds = newValue == level.workSeconds ? nil : newValue }
    }

    var restSeconds: Int {
        get { ownRestSeconds ?? level.restSeconds }
        set { ownRestSeconds = newValue == level.restSeconds ? nil : newValue }
    }

    var hasOwnTimes: Bool { ownMoveSeconds != nil || ownRestSeconds != nil }

    /// Opens the paywall over the app, for a locked workout or plan.
    func requestPro() {
        showsPaywall = true
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        launch = nil
        showsPaywall = false
        tab = .today
        name = ""
        goal = .getFit
        partner = .juno
        level = .intermediate
        ownMoveSeconds = nil
        ownRestSeconds = nil
        limitations = []
        workoutDays = [2, 4, 6]
        reminderOn = false
        reminderMinutes = 18 * 60
        coachLevel = .full
        coachVolume = 1
        autoContinue = true
        healthOn = false
        planStart = Calendar.current.startOfDay(for: .now)
        entitled = false
        paywallSeen = false
        onboardingDone = false
        introDone = false
    }

    private enum Keys {
        static let introDone = "app.introDone"
        static let paywallSeen = "app.paywallSeen"
        static let onboardingDone = "app.onboardingDone"
        static let entitled = "app.entitled"
        static let name = "app.name"
        static let goal = "app.goal"
        static let partner = "app.partner"
        static let level = "app.level"
        static let moveSeconds = "app.moveSeconds"
        static let restSeconds = "app.restSeconds"
        static let limitations = "app.limitations"
        static let workoutDays = "app.workoutDays"
        static let reminderOn = "app.reminderOn"
        static let reminderMinutes = "app.reminderMinutes"
        static let coachLevel = "app.coachLevel"
        static let coachVolume = "app.coachVolume"
        static let autoContinue = "app.autoContinue"
        static let healthOn = "app.healthOn"
        static let planStart = "app.planStart"
        static let appearance = "app.appearance"
        static let quickTimers = "app.quickTimers"
    }
}
