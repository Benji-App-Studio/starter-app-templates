import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers, goals, reminders,
/// leaves and looks, and the app's navigation (tab, paywall sheet). Books, sessions and notes
/// live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, app
    }

    // MARK: Routing

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding step id. Multi-choice answers are comma separated.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The one-time offer is shown once, right after the first paywall is closed.
    var offerUsed: Bool { didSet { defaults.set(offerUsed, forKey: Keys.offerUsed) } }

    // MARK: Look

    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var palette: Palette { didSet { defaults.set(palette.rawValue, forKey: Keys.palette) } }
    var ownedPalettes: Set<String> { didSet { defaults.set(Array(ownedPalettes), forKey: Keys.ownedPalettes) } }

    // MARK: Goals

    var name: String { didSet { defaults.set(name, forKey: Keys.name) } }
    var yearlyBooks: Int { didSet { defaults.set(yearlyBooks, forKey: Keys.yearlyBooks) } }
    var dailyGoal: Int { didSet { defaults.set(dailyGoal, forKey: Keys.dailyGoal) } }
    var dailyUnit: GoalUnit { didSet { defaults.set(dailyUnit.rawValue, forKey: Keys.dailyUnit) } }
    var monthlyHours: Int { didSet { defaults.set(monthlyHours, forKey: Keys.monthlyHours) } }
    /// When the goals were set; the yearly goal runs twelve months from here.
    var goalsStart: Date { didSet { defaults.set(goalsStart, forKey: Keys.goalsStart) } }
    /// The streak the reader is aiming for (3, 7, 14 or 30 days); nil until picked after the first session.
    var streakGoal: Int? { didSet { defaults.set(streakGoal, forKey: Keys.streakGoal) } }
    var reminders: [ReminderSlot] { didSet { save(reminders, Keys.reminders) } }

    // MARK: Leaves and rewards

    /// The in-app currency: earned by reading, spent in the Store.
    var leaves: Int { didSet { defaults.set(leaves, forKey: Keys.leaves) } }
    /// Achievement id to the time it was unlocked.
    var unlocked: [String: Date] { didSet { defaults.set(unlocked, forKey: Keys.unlocked) } }
    /// Day numbers a streak freeze was used on; they count as reading days.
    var frozenDays: Set<Int> { didSet { defaults.set(Array(frozenDays), forKey: Keys.frozenDays) } }
    /// Book slots bought with leaves on top of the free limit.
    var extraBookSlots: Int { didSet { defaults.set(extraBookSlots, forKey: Keys.extraBookSlots) } }
    /// One-off rewards already taken ("rate", "invite").
    var claimedRewards: Set<String> { didSet { defaults.set(Array(claimedRewards), forKey: Keys.claimedRewards) } }

    // MARK: Preferences

    var library: LibraryOptions { didSet { save(library, Keys.library) } }
    var showsShareAfterSession: Bool { didSet { defaults.set(showsShareAfterSession, forKey: Keys.showsShare) } }
    var usesDetailedWrapUp: Bool { didSet { defaults.set(usesDetailedWrapUp, forKey: Keys.detailedWrapUp) } }
    var timerTipSeen: Bool { didSet { defaults.set(timerTipSeen, forKey: Keys.timerTipSeen) } }
    /// The system rating prompt is asked for once, on the first arrival in the app.
    var reviewAsked: Bool { didSet { defaults.set(reviewAsked, forKey: Keys.reviewAsked) } }
    var activeSession: ActiveSession? { didSet { save(activeSession, Keys.activeSession) } }

    // MARK: Navigation (not persisted)

    var tab: AppTab = .books
    /// A paywall opened from inside the app (Get Pro, a locked feature).
    var presentedPaywall: PaywallEntry?
    /// Bumped whenever a locked feature is tapped, for the warning haptic.
    var lockedTaps = 0

    var stage: Stage { onboardingDone ? .app : .onboarding }

    /// Books a free account can hold.
    var bookLimit: Int { PaywallConfig.freeBookLimit + extraBookSlots }

    var greetingName: String { name.isEmpty ? "reader" : name }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        offerUsed = defaults.bool(forKey: Keys.offerUsed)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        palette = Palette(rawValue: defaults.string(forKey: Keys.palette) ?? "") ?? .ember
        ownedPalettes = Set(defaults.stringArray(forKey: Keys.ownedPalettes) ?? [Palette.ember.rawValue])
        name = defaults.string(forKey: Keys.name) ?? ""
        yearlyBooks = defaults.object(forKey: Keys.yearlyBooks) as? Int ?? OnboardingConfig.defaultYearlyBooks
        dailyGoal = defaults.object(forKey: Keys.dailyGoal) as? Int ?? OnboardingConfig.defaultDailyMinutes
        dailyUnit = GoalUnit(rawValue: defaults.string(forKey: Keys.dailyUnit) ?? "") ?? .minutes
        monthlyHours = defaults.object(forKey: Keys.monthlyHours) as? Int ?? 30
        goalsStart = defaults.object(forKey: Keys.goalsStart) as? Date ?? .now
        streakGoal = defaults.object(forKey: Keys.streakGoal) as? Int
        reminders = Self.load(defaults, Keys.reminders) ?? ReminderSlot.empty
        leaves = defaults.integer(forKey: Keys.leaves)
        unlocked = defaults.dictionary(forKey: Keys.unlocked) as? [String: Date] ?? [:]
        frozenDays = Set(defaults.array(forKey: Keys.frozenDays) as? [Int] ?? [])
        extraBookSlots = defaults.integer(forKey: Keys.extraBookSlots)
        claimedRewards = Set(defaults.stringArray(forKey: Keys.claimedRewards) ?? [])
        library = Self.load(defaults, Keys.library) ?? LibraryOptions()
        showsShareAfterSession = defaults.object(forKey: Keys.showsShare) as? Bool ?? true
        usesDetailedWrapUp = defaults.object(forKey: Keys.detailedWrapUp) as? Bool ?? true
        timerTipSeen = defaults.bool(forKey: Keys.timerTipSeen)
        reviewAsked = defaults.bool(forKey: Keys.reviewAsked)
        activeSession = Self.load(defaults, Keys.activeSession)
    }

    // MARK: Answers

    func answer(_ id: String) -> String? { answers[id] }

    /// The selected ids of a multi-choice answer, in the order they were picked.
    func choices(_ id: String) -> [String] {
        (answers[id] ?? "").split(separator: ",").map(String.init)
    }

    func toggleChoice(_ option: String, for id: String) {
        var picked = choices(id)
        if let index = picked.firstIndex(of: option) {
            picked.remove(at: index)
        } else {
            picked.append(option)
        }
        answers[id] = picked.isEmpty ? nil : picked.joined(separator: ",")
    }

    // MARK: Paywall

    /// Opens the plans unless the reader is already PRO.
    func presentPaywall(_ entry: PaywallEntry = .plans) {
        guard !entitled else { return }
        presentedPaywall = entry
    }

    /// A locked feature was tapped: a warning haptic, then the plans.
    func lockedTap() {
        lockedTaps += 1
        presentPaywall()
    }

    // MARK: Looks and leaves

    func owns(_ look: Palette) -> Bool {
        entitled || look.price == 0 || ownedPalettes.contains(look.rawValue)
    }

    /// Buys a look with leaves. Returns false when there are not enough.
    func buy(_ look: Palette) -> Bool {
        guard !owns(look) else { return true }
        guard spend(look.price) else { return false }
        ownedPalettes.insert(look.rawValue)
        return true
    }

    func spend(_ amount: Int) -> Bool {
        guard leaves >= amount else { return false }
        leaves -= amount
        return true
    }

    /// Gives a one-off reward the first time only. Returns true when it was given.
    func claim(_ reward: String, leaves amount: Int) -> Bool {
        guard !claimedRewards.contains(reward) else { return false }
        claimedRewards.insert(reward)
        leaves += amount
        return true
    }

    // MARK: Reset

    /// Clears everything the reader made here (goals, leaves, looks, achievements, reminders).
    /// Books and covers are removed by `DataReset`. Onboarding and the subscription stay.
    func clearUserData() {
        leaves = 0
        unlocked = [:]
        frozenDays = []
        extraBookSlots = 0
        claimedRewards = []
        streakGoal = nil
        ownedPalettes = [Palette.ember.rawValue]
        if !entitled { palette = .ember }
        reminders = ReminderSlot.empty
        library = LibraryOptions()
        activeSession = nil
        goalsStart = .now
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        clearUserData()
        answers = [:]
        name = ""
        yearlyBooks = OnboardingConfig.defaultYearlyBooks
        dailyGoal = OnboardingConfig.defaultDailyMinutes
        dailyUnit = .minutes
        monthlyHours = 30
        entitled = false
        offerUsed = false
        palette = .ember
        timerTipSeen = false
        reviewAsked = false
        tab = .books
        presentedPaywall = nil
        onboardingDone = false
    }

    // MARK: Storage

    private func save<Value: Encodable>(_ value: Value?, _ key: String) {
        guard let value, let data = try? JSONEncoder().encode(value) else {
            defaults.removeObject(forKey: key)
            return
        }
        defaults.set(data, forKey: key)
    }

    private static func load<Value: Decodable>(_ defaults: UserDefaults, _ key: String) -> Value? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(Value.self, from: data)
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let offerUsed = "app.offerUsed"
        static let appearance = "app.appearance"
        static let palette = "app.palette"
        static let ownedPalettes = "app.ownedPalettes"
        static let name = "app.name"
        static let yearlyBooks = "goal.yearlyBooks"
        static let dailyGoal = "goal.daily"
        static let dailyUnit = "goal.dailyUnit"
        static let monthlyHours = "goal.monthlyHours"
        static let goalsStart = "goal.start"
        static let streakGoal = "goal.streak"
        static let reminders = "app.reminders"
        static let leaves = "app.leaves"
        static let unlocked = "app.unlocked"
        static let frozenDays = "app.frozenDays"
        static let extraBookSlots = "app.extraBookSlots"
        static let claimedRewards = "app.claimedRewards"
        static let library = "app.library"
        static let showsShare = "app.showsShare"
        static let detailedWrapUp = "app.detailedWrapUp"
        static let timerTipSeen = "app.timerTipSeen"
        static let reviewAsked = "app.reviewAsked"
        static let activeSession = "app.activeSession"
    }
}
