import Observation
import SwiftUI

/// The small persisted state the root view routes on: the funnel stage, the quiz answers and where
/// the quiz stopped, the offer deadline, the daily target when set by hand, and a few app flags.
/// Food, water and weight logs never go here; they live in SwiftData.
@Observable
final class AppModel {
    var funnel: Funnel { didSet { defaults.set(funnel.rawValue, forKey: Keys.funnel) } }
    var answers: QuizAnswers { didSet { defaults.set(answers.values, forKey: Keys.answers) } }
    /// The quiz step to resume on.
    var quizIndex: Int { didSet { defaults.set(quizIndex, forKey: Keys.quizIndex) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool {
        didSet {
            defaults.set(entitled, forKey: Keys.entitled)
            if entitled, [.quiz, .paywall, .wheel, .offer].contains(funnel), quizIndex > 0 {
                funnel = .notifications
            }
        }
    }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// Daily calorie target set by hand in Profile. Nil means "use the one the answers suggest".
    var calorieTarget: Int? { didSet { store(calorieTarget, Keys.calorieTarget) } }
    /// When the 75% offer runs out. Set once, the first time the offer screen opens.
    var offerDeadline: Date? { didSet { store(offerDeadline?.timeIntervalSince1970, Keys.offerDeadline) } }
    /// The Journal offer card was dismissed.
    var offerCardHidden: Bool { didSet { defaults.set(offerCardHidden, forKey: Keys.offerCardHidden) } }
    /// Glasses of 250 ml in the daily water challenge.
    var waterGoal: Int { didSet { defaults.set(waterGoal, forKey: Keys.waterGoal) } }
    var fastingEnabled: Bool { didSet { defaults.set(fastingEnabled, forKey: Keys.fastingEnabled) } }
    /// Fasting hours of the chosen plan (16 means 16:8).
    var fastingHours: Int { didSet { defaults.set(fastingHours, forKey: Keys.fastingHours) } }
    /// When the current fast began, nil while eating.
    var fastStart: Date? { didSet { store(fastStart?.timeIntervalSince1970, Keys.fastStart) } }
    var streakFreezes: Int { didSet { defaults.set(streakFreezes, forKey: Keys.streakFreezes) } }
    /// A meal picked on the first-meal screen; the Journal opens the food search for it once.
    var pendingMeal: Meal?

    /// How long the wheel's offer lasts once unlocked.
    static let offerDuration: TimeInterval = 10 * 60

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        funnel = Funnel(rawValue: defaults.string(forKey: Keys.funnel) ?? "") ?? .quiz
        answers = QuizAnswers(defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:])
        quizIndex = defaults.integer(forKey: Keys.quizIndex)
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        calorieTarget = defaults.object(forKey: Keys.calorieTarget) as? Int
        offerDeadline = (defaults.object(forKey: Keys.offerDeadline) as? Double).map(Date.init(timeIntervalSince1970:))
        offerCardHidden = defaults.bool(forKey: Keys.offerCardHidden)
        waterGoal = defaults.object(forKey: Keys.waterGoal) as? Int ?? 6
        fastingEnabled = defaults.bool(forKey: Keys.fastingEnabled)
        fastingHours = defaults.object(forKey: Keys.fastingHours) as? Int ?? 16
        fastStart = (defaults.object(forKey: Keys.fastStart) as? Double).map(Date.init(timeIntervalSince1970:))
        streakFreezes = defaults.object(forKey: Keys.streakFreezes) as? Int ?? 0
        applyLaunchStage()
    }

    var suggestedTarget: Int { TargetMath.suggestedTarget(answers) }
    var dailyTarget: Int { calorieTarget ?? suggestedTarget }
    var isCustomTarget: Bool { calorieTarget != nil }
    var macroTargets: Macros { TargetMath.macroTargets(calories: dailyTarget) }

    /// Seconds left on the offer, or nil when it never started or has run out.
    func offerRemaining(at date: Date = .now) -> TimeInterval? {
        guard let offerDeadline, !entitled else { return nil }
        let left = offerDeadline.timeIntervalSince(date)
        return left > 0 ? left : nil
    }

    func startOfferIfNeeded() {
        if offerDeadline == nil { offerDeadline = .now.addingTimeInterval(Self.offerDuration) }
    }

    func setDailyTarget(_ target: Int?) {
        calorieTarget = target.map(TargetMath.clamp)
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        answers = QuizAnswers()
        quizIndex = 0
        calorieTarget = nil
        offerDeadline = nil
        offerCardHidden = false
        fastStart = nil
        fastingEnabled = false
        streakFreezes = 0
        entitled = false
        funnel = .quiz
    }

    /// Debug builds accept `-stage <funnel>` (e.g. `-stage wheel`) so QA can open any part of the funnel
    /// with sample answers instead of tapping through the quiz; `-stage quiz -quizStep <id>` opens one step.
    private func applyLaunchStage() {
        #if DEBUG
        guard let raw = defaults.string(forKey: "stage"), let stage = Funnel(rawValue: raw) else { return }
        if answers.values.isEmpty {
            answers = QuizAnswers(["name": "Sam", "goal": "lose", "gender": "female", "age": "29", "height": "165",
                                   "weight": "68", "target": "61", "pace": "1", "active": "seated", "workouts": "1-2"])
            quizIndex = 1
        }
        if stage == .offer { offerDeadline = nil }
        if stage == .quiz, let id = defaults.string(forKey: "quizStep"), let index = QuizNavigator.index(of: id) {
            quizIndex = index
        }
        funnel = stage
        #endif
    }

    private func store(_ value: (some Any)?, _ key: String) {
        if let value { defaults.set(value, forKey: key) } else { defaults.removeObject(forKey: key) }
    }

    private enum Keys {
        static let funnel = "app.funnel"
        static let answers = "app.answers"
        static let quizIndex = "app.quizIndex"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let calorieTarget = "app.calorieTarget"
        static let offerDeadline = "app.offerDeadline"
        static let offerCardHidden = "app.offerCardHidden"
        static let waterGoal = "app.waterGoal"
        static let fastingEnabled = "app.fastingEnabled"
        static let fastingHours = "app.fastingHours"
        static let fastStart = "app.fastStart"
        static let streakFreezes = "app.streakFreezes"
    }
}
