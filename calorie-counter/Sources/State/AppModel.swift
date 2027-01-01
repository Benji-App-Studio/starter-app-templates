import Observation
import SwiftUI

/// The small saved state the root view routes on: the stage, the quiz answers and where the quiz stopped,
/// the daily goal when it was set by hand, and the switches of the day page. Food, water, weight and
/// activities never go here; they live in SwiftData.
@Observable
final class AppModel {
    var funnel: Funnel { didSet { defaults.set(funnel.rawValue, forKey: Keys.funnel) } }
    var answers: QuizAnswers { didSet { defaults.set(answers.values, forKey: Keys.answers) } }
    /// The id of the question to come back to.
    var quizStep: String { didSet { defaults.set(quizStep, forKey: Keys.quizStep) } }
    /// The answers before "Change my answers", so going back out changes nothing. Nil in the first quiz.
    private var answersBefore: [String: String]? { didSet { store(answersBefore, Keys.answersBefore) } }
    /// Someone who uses the app is changing the answers: the quiz ends in the app, not at the price.
    var isChangingAnswers: Bool { answersBefore != nil }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool {
        didSet {
            defaults.set(entitled, forKey: Keys.entitled)
            if entitled, funnel == .paywall || funnel == .offer { funnel = .mealtimes }
        }
    }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// Daily goal set by hand. Nil means "use the one the answers suggest".
    var calorieTarget: Int? { didSet { store(calorieTarget, Keys.calorieTarget) } }
    /// The person has seen the welcome price. From then on it stays in the plan list, with no end date.
    var hasWelcomePrice: Bool { didSet { store(hasWelcomePrice ? Date.now.timeIntervalSince1970 : nil, Keys.welcomePrice) } }

    /// Glasses of 250 ml.
    var waterGoal: Int { didSet { defaults.set(waterGoal, forKey: Keys.waterGoal) } }
    var showsWater: Bool { didSet { defaults.set(showsWater, forKey: Keys.showsWater) } }
    var showsActivity: Bool { didSet { defaults.set(showsActivity, forKey: Keys.showsActivity) } }
    var fastingEnabled: Bool { didSet { defaults.set(fastingEnabled, forKey: Keys.fastingEnabled) } }
    /// Fasting hours of the chosen plan (16 means 16:8).
    var fastingHours: Int { didSet { defaults.set(fastingHours, forKey: Keys.fastingHours) } }
    /// When the current fast began, nil while eating.
    var fastStart: Date? { didSet { store(fastStart?.timeIntervalSince1970, Keys.fastStart) } }
    var reminders: MealReminders { didSet { defaults.set(try? JSONEncoder().encode(reminders), forKey: Keys.reminders) } }
    var readLessons: Set<String> { didSet { defaults.set(readLessons.sorted(), forKey: Keys.readLessons) } }

    /// The day it is now. Views read this and never ask the clock, so an app left open over midnight moves on.
    private(set) var today: Int
    /// A meal picked on the first-bite screen; the day page opens its food search once.
    var pendingMeal: Meal?

    /// The question "Change my answers" starts with.
    static let firstChange = "goal"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        funnel = Funnel(saved: defaults.string(forKey: Keys.funnel))
        answers = QuizAnswers(defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:])
        quizStep = defaults.string(forKey: Keys.quizStep)
            ?? QuizNavigator.step(savedIndex: defaults.integer(forKey: Keys.quizIndex))
        answersBefore = defaults.dictionary(forKey: Keys.answersBefore) as? [String: String]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        calorieTarget = defaults.object(forKey: Keys.calorieTarget) as? Int
        hasWelcomePrice = defaults.object(forKey: Keys.welcomePrice) != nil
        waterGoal = defaults.object(forKey: Keys.waterGoal) as? Int ?? 6
        showsWater = defaults.object(forKey: Keys.showsWater) as? Bool ?? true
        showsActivity = defaults.object(forKey: Keys.showsActivity) as? Bool ?? true
        fastingEnabled = defaults.bool(forKey: Keys.fastingEnabled)
        fastingHours = defaults.object(forKey: Keys.fastingHours) as? Int ?? 16
        fastStart = (defaults.object(forKey: Keys.fastStart) as? Double).map(Date.init(timeIntervalSince1970:))
        reminders = defaults.data(forKey: Keys.reminders).flatMap { try? JSONDecoder().decode(MealReminders.self, from: $0) } ?? MealReminders()
        readLessons = Set(defaults.stringArray(forKey: Keys.readLessons) ?? [])
        today = DayKey.key(for: .now)
        applyLaunchStage()
    }

    /// Weights are stored in kilograms; this only changes what is shown.
    var usesPounds: Bool {
        get { answers.imperial }
        set { answers["units"] = newValue ? "imperial" : "metric" }
    }

    var suggestedTarget: Int { TargetMath.suggestedTarget(answers) }
    var dailyTarget: Int { calorieTarget ?? suggestedTarget }
    var macroTargets: Macros { TargetMath.macroTargets(calories: dailyTarget) }
    /// The sprinkles on the donut: the macro shares of the plan.
    var sprinkles: SprinkleMix {
        let goals = macroTargets
        let all = goals.carbs * 4 + goals.protein * 4 + goals.fat * 9
        return SprinkleMix(carbs: goals.carbs * 4 / all, protein: goals.protein * 4 / all, fat: goals.fat * 9 / all)
    }

    /// Called at midnight, when the clock or the time zone changes, and when the app comes back.
    func refreshToday() {
        let now = DayKey.key(for: .now)
        if now != today { today = now }
    }

    /// Takes over what the last quiz page decided: which tiles the day page has, and that fasting is off
    /// when it is not safe.
    func finishQuiz() {
        let extras = answers.selections("extras")
        if answers["extras"] != nil {
            showsWater = extras.contains("water")
            showsActivity = extras.contains("activity")
            fastingEnabled = extras.contains("fasting") && answers.care.allowsFasting
        }
        if !answers.care.allowsFasting {
            fastingEnabled = false
            fastStart = nil
        }
        calorieTarget = nil
        funnel = isChangingAnswers ? .app : entitled ? .mealtimes : .paywall
        answersBefore = nil
        quizStep = "plan"
    }

    /// Opens the quiz again with the answers in it and the weight of today. The logs stay as they are.
    func changeAnswers(weightKg: Double?) {
        answersBefore = answers.values
        if let weightKg { answers["weight"] = String(weightKg) }
        quizStep = Self.firstChange
        funnel = .quiz
    }

    /// Leaves "Change my answers" with everything as it was.
    func cancelChanges() {
        if let answersBefore { answers = QuizAnswers(answersBefore) }
        answersBefore = nil
        funnel = .app
    }

    /// Back to the first launch. The subscription stays: it belongs to the Apple account.
    func deleteEverything() {
        answers = QuizAnswers()
        quizStep = QuizSteps.all[0].id
        answersBefore = nil
        calorieTarget = nil
        hasWelcomePrice = false
        waterGoal = 6
        showsWater = true
        showsActivity = true
        fastingEnabled = false
        fastingHours = 16
        fastStart = nil
        reminders = MealReminders()
        readLessons = []
        appearance = .system
        for key in Keys.retired { defaults.removeObject(forKey: key) }
        funnel = .quiz
    }

    /// Debug builds take `-stage <funnel>` (`-stage offer`) to open any part of the first run with sample
    /// answers, and `-stage quiz -quizStep <id>` for one question.
    private func applyLaunchStage() {
        #if DEBUG
        guard let raw = defaults.string(forKey: "stage"), let stage = Funnel(rawValue: raw) else { return }
        if answers.values.isEmpty {
            answers = QuizAnswers(["name": "Sam", "goal": "lose", "gender": "female", "age": "29", "height": "165",
                                   "weight": "68", "target": "61", "pace": "1", "active": "seated", "workouts": "1-2"])
        }
        if stage == .quiz, let id = defaults.string(forKey: "quizStep"), QuizSteps.step(id) != nil { quizStep = id }
        funnel = stage
        #endif
    }

    private func store(_ value: (some Any)?, _ key: String) {
        if let value { defaults.set(value, forKey: key) } else { defaults.removeObject(forKey: key) }
    }

    private enum Keys {
        static let funnel = "app.funnel"
        static let answers = "app.answers"
        static let quizStep = "app.quizStep"
        static let answersBefore = "app.answersBefore"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let calorieTarget = "app.calorieTarget"
        /// Saved as the offer's deadline in version 1. Its presence still means "has seen the price".
        static let welcomePrice = "app.offerDeadline"
        static let waterGoal = "app.waterGoal"
        static let showsWater = "app.showsWater"
        static let showsActivity = "app.showsActivity"
        static let fastingEnabled = "app.fastingEnabled"
        static let fastingHours = "app.fastingHours"
        static let fastStart = "app.fastStart"
        static let reminders = "app.reminders"
        static let readLessons = "app.readLessons"
        /// Version 1 saved the place in the quiz as a number.
        static let quizIndex = "app.quizIndex"
        static let retired = [quizIndex, "app.offerCardHidden", "app.streakFreezes"]
    }
}
