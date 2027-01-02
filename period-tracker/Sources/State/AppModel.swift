import Foundation
import Observation

/// What is kept about the person outside the days: answers, settings and where the app stands. The days are in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable { case onboarding, paywall, app }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// The plans are shown one time after the first start, and can be closed.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    private(set) var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known state of Pro. Renewed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }

    var goal: Goal { didSet { defaults.set(goal.rawValue, forKey: Keys.goal) } }
    /// Nil until the person says it.
    var birthYear: Int? { didSet { defaults.set(birthYear, forKey: Keys.birthYear) } }
    /// Used until enough periods are written down to take an average.
    var periodLength: Int { didSet { defaults.set(periodLength, forKey: Keys.periodLength) } }
    var cycleLength: Int { didSet { defaults.set(cycleLength, forKey: Keys.cycleLength) } }
    /// First day of a period that was started with the button and has not ended.
    var runningStart: Day? { didSet { defaults.set(runningStart?.number, forKey: Keys.runningStart) } }

    var homeTheme: HomeTheme { didSet { defaults.set(homeTheme.rawValue, forKey: Keys.homeTheme) } }
    var showsPosy: Bool { didSet { defaults.set(showsPosy ? "wave" : "none", forKey: Keys.posy) } }
    var showsFertility: Bool { didSet { defaults.set(showsFertility, forKey: Keys.showsFertility) } }
    var isMetric: Bool { didSet { defaults.set(isMetric, forKey: Keys.isMetric) } }

    var periodReminder: Bool { didSet { defaults.set(periodReminder, forKey: Keys.periodReminder) } }
    /// Days before the likely start.
    var periodLeadDays: Int { didSet { defaults.set(periodLeadDays, forKey: Keys.periodLeadDays) } }
    var fertileReminder: Bool { didSet { defaults.set(fertileReminder, forKey: Keys.fertileReminder) } }
    var dailyLogReminder: Bool { didSet { defaults.set(dailyLogReminder, forKey: Keys.dailyLogReminder) } }
    var reminderHour: Int { didSet { defaults.set(reminderHour, forKey: Keys.reminderHour) } }
    /// The reminders do not say what they are about.
    var quietReminders: Bool { didSet { defaults.set(quietReminders, forKey: Keys.quietReminders) } }

    /// The last day on which the flower was seen. On a later day its new petals unfold.
    var seenDay: Day? { didSet { defaults.set(seenDay?.number, forKey: Keys.seenDay) } }

    var stage: Stage { !onboardingDone ? .onboarding : entitled || paywallDismissed ? .app : .paywall }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        // Somebody who used the app before this key was there has seen the plans already.
        paywallDismissed = defaults.object(forKey: Keys.paywallDismissed) as? Bool ?? defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        goal = Goal(rawValue: defaults.string(forKey: Keys.goal) ?? "") ?? .trackPeriod
        birthYear = defaults.object(forKey: Keys.birthYear) as? Int
        periodLength = defaults.object(forKey: Keys.periodLength) as? Int ?? Usual.period
        cycleLength = defaults.object(forKey: Keys.cycleLength) as? Int ?? Usual.cycle
        runningStart = (defaults.object(forKey: Keys.runningStart) as? Int).map(Day.init(number:))
        homeTheme = HomeTheme(rawValue: defaults.string(forKey: Keys.homeTheme) ?? "") ?? .blossom
        showsPosy = defaults.string(forKey: Keys.posy) != "none"
        showsFertility = defaults.object(forKey: Keys.showsFertility) as? Bool ?? true
        isMetric = defaults.object(forKey: Keys.isMetric) as? Bool ?? (Locale.current.measurementSystem != .us)
        periodReminder = defaults.bool(forKey: Keys.periodReminder)
        periodLeadDays = defaults.object(forKey: Keys.periodLeadDays) as? Int ?? Usual.leadDays
        fertileReminder = defaults.bool(forKey: Keys.fertileReminder)
        dailyLogReminder = defaults.bool(forKey: Keys.dailyLogReminder)
        reminderHour = defaults.object(forKey: Keys.reminderHour) as? Int ?? Usual.reminderHour
        quietReminders = defaults.object(forKey: Keys.quietReminders) as? Bool ?? true
        seenDay = (defaults.object(forKey: Keys.seenDay) as? Int).map(Day.init(number:))
    }

    // MARK: Answers

    func answer(_ id: String) -> String? { answers[id] }
    func setAnswer(_ value: String?, for id: String) { answers[id] = value }

    /// Symptom ids that usually come before a period.
    var usualSymptoms: [String] { (answers[AnswerKey.pms] ?? "").split(separator: ",").map(String.init).filter { $0 != "none" } }
    var usesHormones: Bool { answers[AnswerKey.birthControl] == "yes" }
    var isIrregular: Bool { answers[AnswerKey.regular] == "no" }

    /// The age this year, or nil when nobody said it.
    func age(_ today: Day) -> Int? { birthYear.map { today.parts.year - $0 } }
    /// Under 16 there are no words about sex or fertile days anywhere.
    func isChild(_ today: Day) -> Bool { age(today).map { $0 < 16 } ?? false }
    /// Fertile days are a guess from a natural cycle. With hormones there is nothing to guess.
    func canShowFertile(_ today: Day) -> Bool { !usesHormones && !isChild(today) && goal != .pregnancy }

    func cycleInput(periodDays: [Day], today: Day) -> CycleBook.Input {
        CycleBook.Input(periodDays: periodDays, usualPeriod: periodLength, usualCycle: cycleLength, isIrregular: isIrregular,
                        showsFertile: showsFertility && canShowFertile(today), isPregnant: goal == .pregnancy,
                        isTeen: age(today).map { $0 < 19 } ?? false, runningStart: runningStart, today: today)
    }

    // MARK: Start over

    /// Back to the first start. A bought subscription stays with the Apple Account.
    func reset(keepingSubscription: Bool) {
        let keep = [Keys.appearance, Keys.dayStamps] + (keepingSubscription ? [Keys.entitled] : [])
        for key in Keys.all where !keep.contains(key) { defaults.removeObject(forKey: key) }
        let fresh = AppModel(defaults: defaults)
        answers = [:]
        entitled = fresh.entitled
        goal = .trackPeriod
        birthYear = nil
        periodLength = Usual.period
        cycleLength = Usual.cycle
        runningStart = nil
        homeTheme = .blossom
        showsPosy = true
        showsFertility = true
        isMetric = fresh.isMetric
        periodReminder = false
        periodLeadDays = Usual.leadDays
        fertileReminder = false
        dailyLogReminder = false
        reminderHour = Usual.reminderHour
        quietReminders = true
        seenDay = nil
        paywallDismissed = false
        onboardingDone = false
    }

    enum Usual {
        static let period = 5
        static let cycle = 28
        static let leadDays = 2
        static let reminderHour = 20
    }

    /// Names in the store. They stay, so an update keeps everything.
    enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let paywallDismissed = "app.paywallDismissed"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let goal = "cycle.goal"
        static let birthYear = "cycle.birthYear"
        static let periodLength = "cycle.periodLength"
        static let cycleLength = "cycle.cycleLength"
        static let runningStart = "cycle.runningStart"
        static let homeTheme = "home.theme"
        static let posy = "home.buddy"
        static let showsFertility = "home.showsFertility"
        static let showsOvulation = "home.showsOvulation"
        static let isMetric = "app.isMetric"
        static let periodReminder = "reminder.period"
        static let periodLeadDays = "reminder.periodLeadDays"
        static let fertileReminder = "reminder.fertile"
        static let dailyLogReminder = "reminder.dailyLog"
        static let reminderHour = "reminder.hour"
        static let quietReminders = "reminder.quiet"
        static let seenDay = "flower.seenDay"
        /// The saved days are noon GMT, see `DayStamps`.
        static let dayStamps = "data.dayStamps"
        static let all = [onboardingDone, paywallDismissed, answers, entitled, appearance, goal, birthYear, periodLength, cycleLength, runningStart,
                          homeTheme, posy, showsFertility, showsOvulation, isMetric, periodReminder, periodLeadDays, fertileReminder,
                          dailyLogReminder, reminderHour, quietReminders, seenDay]
    }
}
