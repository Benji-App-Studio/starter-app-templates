import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus the family's settings and the local trial.
/// Logged data never goes here; it lives in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var parentName: String { didSet { defaults.set(parentName, forKey: Keys.parentName) } }
    var relationship: Relationship { didSet { defaults.set(relationship.rawValue, forKey: Keys.relationship) } }
    var tracksPostpartum: Bool { didSet { defaults.set(tracksPostpartum, forKey: Keys.postpartum) } }
    var activities: Set<TrackedActivity> {
        didSet { defaults.set(activities.map(\.rawValue).sorted(), forKey: Keys.activities) }
    }
    /// A baby's id, or `Profile.parentID` for the parent's own dashboard.
    var selectedProfile: UUID? { didSet { defaults.set(selectedProfile?.uuidString, forKey: Keys.selectedProfile) } }
    /// Set by the first save; the local free trial runs `TrialConfig.days` from here.
    var trialStartedAt: Date? { didSet { defaults.set(trialStartedAt, forKey: Keys.trialStartedAt) } }
    var units: Units {
        didSet {
            defaults.set(units.volume.rawValue, forKey: Keys.volumeUnit)
            defaults.set(units.body.rawValue, forKey: Keys.bodyUnit)
            defaults.set(units.temperature.rawValue, forKey: Keys.temperatureUnit)
        }
    }
    /// The baby's daytime hours in minutes after midnight. Splits day and night in Trends; bounds nap reminders.
    var dayStartMinutes: Int { didSet { defaults.set(dayStartMinutes, forKey: Keys.dayStart) } }
    var dayEndMinutes: Int { didSet { defaults.set(dayEndMinutes, forKey: Keys.dayEnd) } }

    /// The start of the current day. Screens read this instead of asking the clock, so "Today" moves on
    /// at midnight while the app stays open.
    private(set) var today = Calendar.current.startOfDay(for: .now)
    /// The note over the tab bar after a one-tap action.
    var note: PillNote?
    /// A new entry that is not in the nest yet: it is woven in once nothing covers the home screen.
    var fresh: UUID?
    /// The first save just started the trial; the main screen says so once nothing covers it.
    var announcesTrial = false

    /// The parent's name, or "You" when it was left out.
    var parentTitle: String { parentName.isEmpty ? "You" : parentName }

    var stage: Stage { onboardingDone ? .app : .onboarding }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        parentName = defaults.string(forKey: Keys.parentName) ?? ""
        relationship = Relationship(rawValue: defaults.string(forKey: Keys.relationship) ?? "") ?? .mother
        tracksPostpartum = defaults.bool(forKey: Keys.postpartum)
        let stored = (defaults.stringArray(forKey: Keys.activities) ?? []).compactMap(TrackedActivity.init)
        activities = defaults.object(forKey: Keys.activities) == nil ? Set(TrackedActivity.allCases) : Set(stored)
        selectedProfile = defaults.string(forKey: Keys.selectedProfile).flatMap(UUID.init)
        trialStartedAt = defaults.object(forKey: Keys.trialStartedAt) as? Date
        let usual = defaults.bool(forKey: Keys.onboardingDone) ? Units.beforeSettings : .regional
        units = Units(
            volume: VolumeUnit(rawValue: defaults.string(forKey: Keys.volumeUnit) ?? "") ?? usual.volume,
            body: BodyUnit(rawValue: defaults.string(forKey: Keys.bodyUnit) ?? "") ?? usual.body,
            temperature: TemperatureUnit(rawValue: defaults.string(forKey: Keys.temperatureUnit) ?? "") ?? usual.temperature)
        dayStartMinutes = defaults.object(forKey: Keys.dayStart) as? Int ?? 420
        dayEndMinutes = defaults.object(forKey: Keys.dayEnd) as? Int ?? 1140
        // Written down at once, so finishing onboarding or a move abroad never changes them.
        defaults.set(units.volume.rawValue, forKey: Keys.volumeUnit)
        defaults.set(units.body.rawValue, forKey: Keys.bodyUnit)
        defaults.set(units.temperature.rawValue, forKey: Keys.temperatureUnit)
    }

    func refreshToday() {
        let now = Calendar.current.startOfDay(for: .now)
        if now != today { today = now }
    }

    // MARK: Trial and access

    var trialEndsAt: Date? {
        trialStartedAt.map { Calendar.current.date(byAdding: .day, value: TrialConfig.days, to: $0) ?? $0 }
    }

    var isTrialActive: Bool {
        guard let end = trialEndsAt else { return false }
        return end > .now
    }

    var trialDaysLeft: Int {
        guard let end = trialEndsAt else { return TrialConfig.days }
        let seconds = end.timeIntervalSinceNow
        return max(0, Int((seconds / 86_400).rounded(.up)))
    }

    /// Logging is open while subscribed, during the trial, and before the trial has started.
    /// After the trial everything stays readable but new entries need a subscription.
    var canLog: Bool { entitled || trialStartedAt == nil || isTrialActive }

    var isReadOnly: Bool { !canLog }

    /// Where the subscription stands, in a few words.
    var planLine: String {
        if entitled { return "Subscribed" }
        if isTrialActive { return "Free trial · \(trialDaysLeft) \(trialDaysLeft == 1 ? "day" : "days") left" }
        return trialStartedAt == nil ? "No subscription" : "Trial ended · read-only"
    }

    /// Starts the trial on the first save.
    func startTrialIfNeeded() {
        guard trialStartedAt == nil, !entitled else { return }
        trialStartedAt = .now
        announcesTrial = true
    }

    // MARK: Activities

    func isOn(_ activity: TrackedActivity) -> Bool { activities.contains(activity) }

    func set(_ activity: TrackedActivity, on: Bool) {
        if on { activities.insert(activity) } else { activities.remove(activity) }
    }

    func visibleCards(parent: Bool) -> [CardKind] {
        (parent ? CardKind.parent : CardKind.baby).filter { card in card.activities.contains { isOn($0) } }
    }

    // MARK: Reset

    /// Back to first launch. Used by the development rows and "Delete all data".
    func reset() {
        entitled = false
        onboardingDone = false
        parentName = ""
        relationship = .mother
        tracksPostpartum = false
        activities = Set(TrackedActivity.allCases)
        selectedProfile = nil
        trialStartedAt = nil
        dayStartMinutes = 420
        dayEndMinutes = 1140
        appearance = .system
        units = .regional
        note = nil
        fresh = nil
        announcesTrial = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let parentName = "app.parentName"
        static let relationship = "app.relationship"
        static let postpartum = "app.postpartum"
        static let activities = "app.activities"
        static let selectedProfile = "app.selectedProfile"
        static let trialStartedAt = "app.trialStartedAt"
        static let volumeUnit = "app.volumeUnit"
        static let bodyUnit = "app.bodyUnit"
        static let temperatureUnit = "app.temperatureUnit"
        static let dayStart = "app.dayStart"
        static let dayEnd = "app.dayEnd"
    }
}
