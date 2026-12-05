import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers, the person's cycle
/// settings and the app's navigation. Logged days live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding step id. Multi-choice answers are comma separated.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }

    var goal: Goal { didSet { defaults.set(goal.rawValue, forKey: Keys.goal) } }
    var birthYear: Int { didSet { defaults.set(birthYear, forKey: Keys.birthYear) } }
    /// Used for predictions until enough periods are logged to average.
    var periodLength: Int { didSet { defaults.set(periodLength, forKey: Keys.periodLength) } }
    var cycleLength: Int { didSet { defaults.set(cycleLength, forKey: Keys.cycleLength) } }

    var homeTheme: HomeTheme { didSet { defaults.set(homeTheme.rawValue, forKey: Keys.homeTheme) } }
    var buddy: Buddy { didSet { defaults.set(buddy.rawValue, forKey: Keys.buddy) } }
    var showsFertility: Bool { didSet { defaults.set(showsFertility, forKey: Keys.showsFertility) } }
    var showsOvulation: Bool { didSet { defaults.set(showsOvulation, forKey: Keys.showsOvulation) } }

    var periodReminder: Bool { didSet { defaults.set(periodReminder, forKey: Keys.periodReminder) } }
    /// Days before the expected start that the period reminder fires.
    var periodLeadDays: Int { didSet { defaults.set(periodLeadDays, forKey: Keys.periodLeadDays) } }
    var fertileReminder: Bool { didSet { defaults.set(fertileReminder, forKey: Keys.fertileReminder) } }
    var dailyLogReminder: Bool { didSet { defaults.set(dailyLogReminder, forKey: Keys.dailyLogReminder) } }
    var reminderHour: Int { didSet { defaults.set(reminderHour, forKey: Keys.reminderHour) } }

    /// Navigation inside the app. Not persisted.
    var tab: AppTab = .today
    /// A paywall opened from inside the app (a locked routine, the report export).
    var presentedPaywall: PaywallEntry?
    /// The day editor opened from the + button, Today or the calendar.
    var logTarget: LogTarget?
    var showsSettings = false

    var stage: Stage {
        onboardingDone ? .app : .onboarding
    }

    var isPro: Bool { entitled }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        goal = Goal(rawValue: defaults.string(forKey: Keys.goal) ?? "") ?? .trackPeriod
        birthYear = defaults.object(forKey: Keys.birthYear) as? Int ?? Defaults.birthYear
        periodLength = defaults.object(forKey: Keys.periodLength) as? Int ?? Defaults.periodLength
        cycleLength = defaults.object(forKey: Keys.cycleLength) as? Int ?? Defaults.cycleLength
        homeTheme = HomeTheme(rawValue: defaults.string(forKey: Keys.homeTheme) ?? "") ?? .blossom
        buddy = Buddy(rawValue: defaults.string(forKey: Keys.buddy) ?? "") ?? .wave
        showsFertility = defaults.object(forKey: Keys.showsFertility) as? Bool ?? true
        showsOvulation = defaults.object(forKey: Keys.showsOvulation) as? Bool ?? true
        periodReminder = defaults.bool(forKey: Keys.periodReminder)
        periodLeadDays = defaults.object(forKey: Keys.periodLeadDays) as? Int ?? Defaults.periodLeadDays
        fertileReminder = defaults.bool(forKey: Keys.fertileReminder)
        dailyLogReminder = defaults.bool(forKey: Keys.dailyLogReminder)
        reminderHour = defaults.object(forKey: Keys.reminderHour) as? Int ?? Defaults.reminderHour
    }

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

    /// Symptoms picked on the PMS question, shown on Today around the period.
    var pmsSymptoms: [String] {
        CycleConfig.pmsOptions.filter { choices(AnswerKey.pms).contains($0.id) }.map(\.title)
    }

    /// "Yes" to either cycle question means predictions are shown as a range.
    var isIrregular: Bool {
        answer(AnswerKey.regular) == "no" || answer(AnswerKey.unexpected) == "yes"
    }

    var onBirthControl: Bool { answer(AnswerKey.birthControl) == "yes" }

    /// The fertility line on Today is hidden on birth control or when switched off.
    var showsFertilityLine: Bool { showsFertility && !onBirthControl && goal != .pregnancy }

    var age: Int {
        Calendar.current.component(.year, from: .now) - birthYear
    }

    /// Opens the day editor for a day.
    func openLog(_ day: Date = .now) {
        logTarget = LogTarget(day: DayKey.of(day))
    }

    /// Locked features open the paywall as a sheet.
    func presentPaywall(_ entry: PaywallEntry = .plans) {
        guard !entitled else { return }
        presentedPaywall = entry
    }

    /// Back to first launch: answers, settings and routing. Delete all data keeps the subscription;
    /// the development Reset also clears the mock purchase.
    func reset(keepingSubscription: Bool = false) {
        answers = [:]
        if !keepingSubscription { entitled = false }
        goal = .trackPeriod
        birthYear = Defaults.birthYear
        periodLength = Defaults.periodLength
        cycleLength = Defaults.cycleLength
        homeTheme = .blossom
        buddy = .wave
        showsFertility = true
        showsOvulation = true
        periodReminder = false
        periodLeadDays = Defaults.periodLeadDays
        fertileReminder = false
        dailyLogReminder = false
        reminderHour = Defaults.reminderHour
        tab = .today
        logTarget = nil
        presentedPaywall = nil
        showsSettings = false
        onboardingDone = false
    }

    enum Defaults {
        static let birthYear = 1998
        static let periodLength = 5
        static let cycleLength = 28
        static let periodLeadDays = 2
        static let reminderHour = 20
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let goal = "cycle.goal"
        static let birthYear = "cycle.birthYear"
        static let periodLength = "cycle.periodLength"
        static let cycleLength = "cycle.cycleLength"
        static let homeTheme = "home.theme"
        static let buddy = "home.buddy"
        static let showsFertility = "home.showsFertility"
        static let showsOvulation = "home.showsOvulation"
        static let periodReminder = "reminder.period"
        static let periodLeadDays = "reminder.periodLeadDays"
        static let fertileReminder = "reminder.fertile"
        static let dailyLogReminder = "reminder.dailyLog"
        static let reminderHour = "reminder.hour"
    }
}
