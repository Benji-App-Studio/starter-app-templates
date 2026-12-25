import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus the onboarding answers, the profile and
/// preferences. Class history, photos and achievements live in SwiftData.
@Observable
final class AppModel {
    /// In order: the chat, the soft paywall, the calories step and the program
    /// offer, then the app.
    enum Stage: Hashable {
        case chat, paywall, setup, app
    }

    enum Tab: Hashable {
        case home, classes, programs, activity, search
    }

    // MARK: Routing

    /// The onboarding chat step to resume on, so a relaunch mid-chat picks up where it left off.
    var chatStep: ChatStep { didSet { defaults.set(chatStep.rawValue, forKey: Keys.chatStep) } }
    var chatDone: Bool { didSet { defaults.set(chatDone, forKey: Keys.chatDone) } }
    var paywallSeen: Bool { didSet { defaults.set(paywallSeen, forKey: Keys.paywallSeen) } }
    var setupDone: Bool { didSet { defaults.set(setupDone, forKey: Keys.setupDone) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }

    var stage: Stage {
        if !chatDone { return .chat }
        if !paywallSeen && !entitled { return .paywall }
        if !setupDone { return .setup }
        return .app
    }

    // MARK: Onboarding answers

    var goal: MainGoal? { didSet { store(goal, Keys.goal) } }
    var startFocus: StartFocus? { didSet { store(startFocus, Keys.startFocus) } }
    var familiarity: Familiarity? { didSet { store(familiarity, Keys.familiarity) } }
    var flexibility: Flexibility? { didSet { store(flexibility, Keys.flexibility) } }
    var routine: DailyRoutine? { didSet { store(routine, Keys.routine) } }
    var exercise: ExerciseFrequency? { didSet { store(exercise, Keys.exercise) } }
    var birthDate: Date? { didSet { defaults.set(birthDate, forKey: Keys.birthDate) } }
    var preferences: Set<FitnessPreference> {
        didSet { defaults.set(preferences.map(\.rawValue).sorted(), forKey: Keys.preferences) }
    }
    var sleep: SleepHours? { didSet { store(sleep, Keys.sleep) } }
    var water: WaterIntake? { didSet { store(water, Keys.water) } }
    var sex: Sex? { didSet { store(sex, Keys.sex) } }

    // MARK: Profile and preferences

    var name: String { didSet { defaults.set(name, forKey: Keys.name) } }
    var level: Level { didSet { defaults.set(level.rawValue, forKey: Keys.level) } }
    var weightKg: Double? { didSet { defaults.set(weightKg, forKey: Keys.weightKg) } }
    var heightCm: Double? { didSet { defaults.set(heightCm, forKey: Keys.heightCm) } }
    var usesMetric: Bool { didSet { defaults.set(usesMetric, forKey: Keys.usesMetric) } }
    var tracksCalories: Bool { didSet { defaults.set(tracksCalories, forKey: Keys.tracksCalories) } }
    /// The program shown as "My program" on Home.
    var activeProgramID: String? { didSet { defaults.set(activeProgramID, forKey: Keys.activeProgramID) } }
    var voiceCues: Bool { didSet { defaults.set(voiceCues, forKey: Keys.voiceCues) } }
    /// The "Please read" tips before a class, until "Don't show this again".
    var showsClassTips: Bool { didSet { defaults.set(showsClassTips, forKey: Keys.showsClassTips) } }
    var reminderOn: Bool { didSet { defaults.set(reminderOn, forKey: Keys.reminderOn) } }
    var reminderMinutes: Int { didSet { defaults.set(reminderMinutes, forKey: Keys.reminderMinutes) } }
    var healthOn: Bool { didSet { defaults.set(healthOn, forKey: Keys.healthOn) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// Development only: every hold lasts five seconds, so a class can be checked quickly.
    var quickTimers: Bool { didSet { defaults.set(quickTimers, forKey: Keys.quickTimers) } }

    // MARK: Screen state, not persisted

    var tab: Tab = .home
    var showsPaywall = false
    var showsProfile = false
    var showsSettings = false
    var toast: String?

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        chatStep = ChatStep(rawValue: defaults.integer(forKey: Keys.chatStep)) ?? .welcome
        chatDone = defaults.bool(forKey: Keys.chatDone)
        paywallSeen = defaults.bool(forKey: Keys.paywallSeen)
        setupDone = defaults.bool(forKey: Keys.setupDone)
        entitled = defaults.bool(forKey: Keys.entitled)
        goal = Self.load(defaults, Keys.goal)
        startFocus = Self.load(defaults, Keys.startFocus)
        familiarity = Self.load(defaults, Keys.familiarity)
        flexibility = Self.load(defaults, Keys.flexibility)
        routine = Self.load(defaults, Keys.routine)
        exercise = Self.load(defaults, Keys.exercise)
        birthDate = defaults.object(forKey: Keys.birthDate) as? Date
        preferences = Set((defaults.stringArray(forKey: Keys.preferences) ?? []).compactMap(FitnessPreference.init))
        sleep = Self.load(defaults, Keys.sleep)
        water = Self.load(defaults, Keys.water)
        sex = Self.load(defaults, Keys.sex)
        name = defaults.string(forKey: Keys.name) ?? ""
        level = Level(rawValue: defaults.integer(forKey: Keys.level)) ?? .beginner
        weightKg = defaults.object(forKey: Keys.weightKg) as? Double
        heightCm = defaults.object(forKey: Keys.heightCm) as? Double
        usesMetric = defaults.object(forKey: Keys.usesMetric) as? Bool ?? (Locale.current.measurementSystem != .us)
        tracksCalories = defaults.object(forKey: Keys.tracksCalories) as? Bool ?? true
        activeProgramID = defaults.string(forKey: Keys.activeProgramID)
        voiceCues = defaults.object(forKey: Keys.voiceCues) as? Bool ?? true
        showsClassTips = defaults.object(forKey: Keys.showsClassTips) as? Bool ?? true
        reminderOn = defaults.bool(forKey: Keys.reminderOn)
        reminderMinutes = defaults.object(forKey: Keys.reminderMinutes) as? Int ?? 19 * 60
        healthOn = defaults.bool(forKey: Keys.healthOn)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        quickTimers = defaults.bool(forKey: Keys.quickTimers)
    }

    // MARK: Derived

    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "You" : trimmed
    }

    var initials: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "" : String(trimmed.prefix(1)).uppercased()
    }

    /// The starting level the answers point to: how long you have stretched and how flexible you
    /// feel. From 65 it starts one level gentler, with shorter holds.
    var suggestedLevel: Level {
        let experienced = familiarity == .sixMonths || familiarity == .overYear
        let new = familiarity == nil || familiarity == .never || familiarity == .recently
        let level: Level = switch flexibility {
        case .pretty: experienced ? .advanced : .intermediate
        case .notAtAll: experienced ? .intermediate : .beginner
        default: new ? .beginner : .intermediate
        }
        guard let age, age >= 65 else { return level }
        return Level(rawValue: level.rawValue - 1) ?? .beginner
    }

    var recommendedProgram: StretchProgram? {
        Catalog.program(startFocus?.programID ?? "full-body-health")
    }

    var activeProgram: StretchProgram? { activeProgramID.flatMap(Catalog.program) }

    var age: Int? {
        guard let birthDate else { return nil }
        return Calendar.current.dateComponents([.year], from: birthDate, to: .now).year
    }

    /// Weight for the calorie estimate: yours if you gave it, a typical adult's otherwise.
    var estimateWeightKg: Double {
        if let weightKg { return weightKg }
        return switch sex {
        case .male: 78
        case .female: 64
        default: 70
        }
    }

    /// Calories for stretching, using a MET of 2.3 (light stretching) and your weight.
    func calories(seconds: Int) -> Int {
        guard tracksCalories else { return 0 }
        return Int((2.3 * estimateWeightKg * Double(seconds) / 3600).rounded())
    }

    /// Hold length for a step, at your level (or five seconds with quick timers in debug builds).
    func hold(_ seconds: Int, level: Level? = nil) -> Int {
        #if DEBUG
        if quickTimers { return 5 }
        #endif
        return (level ?? self.level).hold(seconds)
    }

    func isUnlocked(_ item: StretchClass) -> Bool { entitled || item.isFree }

    func isUnlocked(_ program: StretchProgram) -> Bool { entitled || program.isFree }

    // MARK: Actions

    /// Opens the paywall from the root, for screens that are not inside a sheet. Class and program
    /// pages present their own, so it works inside sheets too.
    func requestPro() {
        showsPaywall = true
    }

    func showToast(_ text: String) {
        toast = text
    }

    /// The details that say who you are. "Delete my data" in Settings removes them with the history.
    func clearPersonalDetails() {
        name = ""
        sex = nil
        birthDate = nil
        weightKg = nil
        heightCm = nil
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        showsPaywall = false
        showsProfile = false
        showsSettings = false
        tab = .home
        goal = nil
        startFocus = nil
        familiarity = nil
        flexibility = nil
        routine = nil
        exercise = nil
        birthDate = nil
        preferences = []
        sleep = nil
        water = nil
        sex = nil
        name = ""
        level = .beginner
        weightKg = nil
        heightCm = nil
        tracksCalories = true
        activeProgramID = nil
        voiceCues = true
        showsClassTips = true
        reminderOn = false
        reminderMinutes = 19 * 60
        healthOn = false
        entitled = false
        setupDone = false
        paywallSeen = false
        chatDone = false
        chatStep = .welcome
    }

    // MARK: Storage

    private func store<Value: RawRepresentable>(_ value: Value?, _ key: String) where Value.RawValue == String {
        defaults.set(value?.rawValue, forKey: key)
    }

    private static func load<Value: RawRepresentable>(_ defaults: UserDefaults, _ key: String) -> Value?
    where Value.RawValue == String {
        guard let raw = defaults.string(forKey: key) else { return nil }
        return Value(rawValue: raw)
    }

    private enum Keys {
        static let chatStep = "app.chatStep"
        static let chatDone = "app.chatDone"
        static let paywallSeen = "app.paywallSeen"
        static let setupDone = "app.setupDone"
        static let entitled = "app.entitled"
        static let goal = "answer.goal"
        static let startFocus = "answer.startFocus"
        static let familiarity = "answer.familiarity"
        static let flexibility = "answer.flexibility"
        static let routine = "answer.routine"
        static let exercise = "answer.exercise"
        static let birthDate = "answer.birthDate"
        static let preferences = "answer.preferences"
        static let sleep = "answer.sleep"
        static let water = "answer.water"
        static let sex = "answer.sex"
        static let name = "profile.name"
        static let level = "profile.level"
        static let weightKg = "profile.weightKg"
        static let heightCm = "profile.heightCm"
        static let usesMetric = "profile.usesMetric"
        static let tracksCalories = "profile.tracksCalories"
        static let activeProgramID = "program.active"
        static let voiceCues = "pref.voiceCues"
        static let showsClassTips = "pref.showsClassTips"
        static let reminderOn = "pref.reminderOn"
        static let reminderMinutes = "pref.reminderMinutes"
        static let healthOn = "pref.healthOn"
        static let appearance = "pref.appearance"
        static let quickTimers = "debug.quickTimers"
    }
}
