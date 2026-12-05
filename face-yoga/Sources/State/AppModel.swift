import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers, the reminder and
/// the app's navigation (tab, paywall sheet). Feature data lives in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, setup, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding step id. Multi-choice answers are comma separated.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The paywall is soft: once closed (or bought through) it does not come back on launch.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    /// The two pages after the paywall (notifications, privacy) have been seen.
    var setupDone: Bool { didSet { defaults.set(setupDone, forKey: Keys.setupDone) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// Training reminder: on or off, weekdays as `Calendar` numbers (1 = Sunday) and minutes after midnight.
    var reminderOn: Bool { didSet { defaults.set(reminderOn, forKey: Keys.reminderOn) } }
    var reminderDays: Set<Int> { didSet { defaults.set(reminderDays.sorted(), forKey: Keys.reminderDays) } }
    var reminderMinutes: Int { didSet { defaults.set(reminderMinutes, forKey: Keys.reminderMinutes) } }
    /// Ids of liked tips and recipes.
    var likes: Set<String> { didSet { defaults.set(likes.sorted(), forKey: Keys.likes) } }
    /// The bundled avatar shown on Me.
    var avatar: String { didSet { defaults.set(avatar, forKey: Keys.avatar) } }

    /// Navigation inside the app. Not persisted.
    var tab: AppTab = .exercise
    /// The paywall opened from inside the app (a locked course, Membership).
    var showsPaywall = false

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        if !paywallDismissed { return .paywall }
        return setupDone ? .app : .setup
    }

    var profile: Profile { Profile(answers: answers) }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        setupDone = defaults.bool(forKey: Keys.setupDone)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        reminderOn = defaults.bool(forKey: Keys.reminderOn)
        reminderDays = Set(defaults.array(forKey: Keys.reminderDays) as? [Int] ?? RemindersConfig.defaultDays)
        reminderMinutes = defaults.object(forKey: Keys.reminderMinutes) as? Int ?? RemindersConfig.defaultMinutes
        likes = Set(defaults.stringArray(forKey: Keys.likes) ?? [])
        avatar = defaults.string(forKey: Keys.avatar) ?? Art.miraFront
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

    /// Locked content opens the plans as a sheet.
    func presentPaywall() {
        guard !entitled else { return }
        showsPaywall = true
    }

    func toggleLike(_ id: String) {
        if likes.contains(id) { likes.remove(id) } else { likes.insert(id) }
    }

    /// Forgets what "Delete all data" should forget, and keeps the subscription and the theme.
    func clearPersonalData() {
        likes = []
        reminderOn = false
        reminderDays = Set(RemindersConfig.defaultDays)
        reminderMinutes = RemindersConfig.defaultMinutes
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        answers = [:]
        entitled = false
        paywallDismissed = false
        setupDone = false
        showsPaywall = false
        tab = .exercise
        avatar = Art.miraFront
        clearPersonalData()
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let paywallDismissed = "app.paywallDismissed"
        static let setupDone = "app.setupDone"
        static let appearance = "app.appearance"
        static let reminderOn = "app.reminderOn"
        static let reminderDays = "app.reminderDays"
        static let reminderMinutes = "app.reminderMinutes"
        static let likes = "app.likes"
        static let avatar = "app.avatar"
    }
}
