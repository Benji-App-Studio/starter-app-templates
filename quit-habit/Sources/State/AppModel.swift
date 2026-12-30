import Observation
import SwiftData
import SwiftUI

/// The small persisted state the root view routes on, plus the profile and preferences.
/// Logged data (check-ins, cravings, trophies…) lives in SwiftData.
@Observable
final class AppModel {
    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var profile: UserProfile { didSet { store(profile, Keys.profile) } }
    var avatar: AvatarStyle { didSet { store(avatar, Keys.avatar) } }
    var reminder: ReminderSettings { didSet { store(reminder, Keys.reminder) } }
    /// Goals already celebrated, so each "+50" shows once.
    var seenGoals: Set<String> { didSet { defaults.set(Array(seenGoals), forKey: Keys.seenGoals) } }
    /// The "customize your avatar" bubble after onboarding.
    var showsAvatarTip: Bool { didSet { defaults.set(showsAvatarTip, forKey: Keys.avatarTip) } }
    /// The reminder pre-prompt is offered once, after the first check-in.
    var reminderPromptShown: Bool { didSet { defaults.set(reminderPromptShown, forKey: Keys.reminderPrompt) } }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .light
        profile = Self.load(UserProfile.self, Keys.profile, defaults) ?? UserProfile()
        avatar = Self.load(AvatarStyle.self, Keys.avatar, defaults) ?? AvatarStyle()
        reminder = Self.load(ReminderSettings.self, Keys.reminder, defaults) ?? ReminderSettings()
        seenGoals = Set(defaults.stringArray(forKey: Keys.seenGoals) ?? [])
        showsAvatarTip = defaults.bool(forKey: Keys.avatarTip)
        reminderPromptShown = defaults.bool(forKey: Keys.reminderPrompt)
    }

    /// Takes everything that is already reached as celebrated: after onboarding for someone who quit
    /// before, after a changed quit date, and after sample data.
    func markGoalsSeen(in context: ModelContext, now: Date = .now) {
        let snapshot = Tally.snapshot(profile: profile, in: context, now: now)
        seenGoals.formUnion(GoalBook.reached(in: snapshot).map(\.id))
        if snapshot.money >= ProgramConfig.piggyTarget {
            TrophyAwarder.award(.piggy, in: context, celebrations: nil, celebrate: false)
        }
    }

    /// Back to first launch. Used by Reset in debug builds.
    func reset() {
        profile = UserProfile()
        avatar = AvatarStyle()
        reminder = ReminderSettings()
        seenGoals = []
        showsAvatarTip = false
        reminderPromptShown = false
        entitled = false
        appearance = .light
        onboardingDone = false
    }

    private func store(_ value: some Encodable, _ key: String) {
        defaults.set(try? JSONEncoder().encode(value), forKey: key)
    }

    private static func load<T: Decodable>(_ type: T.Type, _ key: String, _ defaults: UserDefaults) -> T? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let profile = "app.profile"
        static let avatar = "app.avatar"
        static let reminder = "app.reminder"
        static let seenGoals = "app.seenGoals"
        static let avatarTip = "app.avatarTip"
        static let reminderPrompt = "app.reminderPrompt"
    }
}
