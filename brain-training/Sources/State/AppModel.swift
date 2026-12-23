import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers, preferences and the
/// app's navigation. Scores, workouts, self-checks and achievements live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding step id. Multi-choice answers are comma separated.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The paywall is soft: once closed (or bought) the pages after onboarding do not come back.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// Game haptics (answers, countdown, lives). System controls keep their own feedback.
    var hapticsOn: Bool { didSet { defaults.set(hapticsOn, forKey: Keys.hapticsOn) } }
    var reminder: DailyReminder {
        didSet {
            defaults.set(reminder.isOn, forKey: Keys.reminderOn)
            defaults.set(reminder.hour, forKey: Keys.reminderHour)
            defaults.set(reminder.minute, forKey: Keys.reminderMinute)
        }
    }

    /// Navigation inside the app. Not persisted.
    var tab: AppTab = .games
    /// A paywall opened from inside the app (a locked game or test, Settings).
    var presentedPaywall: PaywallEntry?
    /// The achievement banner currently showing.
    var toast: Toast?
    private var queuedToasts: [Toast] = []
    /// The one timer that moves the banner on, so every place that shows it agrees.
    private var toastTask: Task<Void, Never>?

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return paywallDismissed ? .app : .paywall
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        hapticsOn = defaults.object(forKey: Keys.hapticsOn) as? Bool ?? true
        reminder = DailyReminder(
            isOn: defaults.bool(forKey: Keys.reminderOn),
            hour: defaults.object(forKey: Keys.reminderHour) as? Int ?? 19,
            minute: defaults.object(forKey: Keys.reminderMinute) as? Int ?? 0
        )
    }

    // MARK: Onboarding answers

    func answer(_ id: String) -> String? {
        answers[id]
    }

    /// The selected ids of a multi-choice answer.
    func choices(_ id: String) -> Set<String> {
        Set((answers[id] ?? "").split(separator: ",").map(String.init))
    }

    func setAnswer(_ value: String?, for id: String) {
        answers[id] = value
    }

    /// Skills picked in "Which areas would you like to improve?" first, then the rest. Orders the
    /// library and the workout.
    var focusAreas: [SkillCategory] {
        let picked = choices(OnboardingConfig.areasID)
        let first = SkillCategory.allCases.filter { picked.contains($0.rawValue) }
        return first + SkillCategory.allCases.filter { !picked.contains($0.rawValue) }
    }

    /// Games in the daily workout, from "Set your daily goal".
    var workoutLength: Int {
        switch answer(OnboardingConfig.dailyGoalID) {
        case "5": 3
        case "20": 5
        default: 4
        }
    }

    /// The self-check to recommend first, from "What would you like to uncover about yourself?".
    var recommendedTest: SelfTest {
        let picked = choices(OnboardingConfig.uncoverID)
        return TestLibrary.all.first { picked.contains($0.id) && canTake($0) } ?? TestLibrary.reasoning
    }

    // MARK: Access

    /// Pro, a free game, or today's game of the day.
    func canPlay(_ game: GameKind, on date: Date = .now) -> Bool {
        entitled || game.isFree || GameKind.ofTheDay(date) == game
    }

    func canTake(_ test: SelfTest) -> Bool {
        entitled || test.isFree
    }

    /// Locked content opens the plans as a sheet.
    func presentPaywall() {
        guard !entitled else { return }
        presentedPaywall = .plans
    }

    // MARK: Achievement banner

    func announce(_ achievements: [Achievement]) {
        queuedToasts += achievements.map { Toast(achievement: $0) }
        if toast == nil { showNextToast() }
    }

    /// Shows the next queued banner (or none) and holds it for 2.6 seconds.
    func showNextToast() {
        toastTask?.cancel()
        toast = queuedToasts.isEmpty ? nil : queuedToasts.removeFirst()
        guard toast != nil else { return }
        toastTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled else { return }
            self?.showNextToast()
        }
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        answers = [:]
        entitled = false
        paywallDismissed = false
        reminder = DailyReminder()
        hapticsOn = true
        appearance = .system
        tab = .games
        presentedPaywall = nil
        queuedToasts = []
        toastTask?.cancel()
        toast = nil
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let paywallDismissed = "app.paywallDismissed"
        static let appearance = "app.appearance"
        static let hapticsOn = "app.hapticsOn"
        static let reminderOn = "app.reminderOn"
        static let reminderHour = "app.reminderHour"
        static let reminderMinute = "app.reminderMinute"
    }
}
