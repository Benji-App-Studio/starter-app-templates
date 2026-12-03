import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers, favourites and the
/// night settings (default timer, fade-out, sleep goal). Saved mixes and nights live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, tour, app
    }

    static let defaultTimerMinutes = 45
    static let defaultFadeSeconds = 60
    static let defaultGoalMinutes = 8 * 60
    /// The fade-out lengths Settings cycles through.
    static let fadeOptions = [30, 60, 120, 180]

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// The first paywall was closed with its X. The app opens; locked sounds bring the paywall back.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    /// Dozy's welcome tour and the "how did you hear about us" question after the paywall.
    var tourDone: Bool { didSet { defaults.set(tourDone, forKey: Keys.tourDone) } }
    /// Keyed by the onboarding question id. Multi-select answers are comma separated.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// Dark unless the person picks otherwise: night is this app's native state.
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// The sleep timer a new mix starts with; nil plays until stopped.
    var timerMinutes: Int? {
        // 0 is stored for "off", so a missing key still means "never set".
        didSet { defaults.set(timerMinutes ?? 0, forKey: Keys.timerMinutes) }
    }
    /// How long the mix takes to fade out when the timer ends.
    var fadeSeconds: Int { didSet { defaults.set(fadeSeconds, forKey: Keys.fadeSeconds) } }
    /// Hours of sleep the person wants, in minutes. Set on the ruler in onboarding and in Profile.
    var goalMinutes: Int { didSet { defaults.set(goalMinutes, forKey: Keys.goalMinutes) } }
    /// Hearted sounds, by raw value.
    var favorites: Set<String> { didSet { defaults.set(Array(favorites), forKey: Keys.favorites) } }

    /// The selected tab. Not persisted: the app opens on Home.
    var tab: AppTab = .home
    /// The shelf Sounds opens on when Home sends the person there.
    var soundsFilter: SoundCategory?
    /// Sheets any tab can raise: the paywall (a locked sound), the mixer (the mini player), Profile.
    var presentsPaywall = false
    var presentsMixer = false
    var presentsProfile = false

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        if !entitled && !paywallDismissed { return .paywall }
        return tourDone ? .app : .tour
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        tourDone = defaults.bool(forKey: Keys.tourDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .dark
        if let stored = defaults.object(forKey: Keys.timerMinutes) as? Int {
            timerMinutes = stored > 0 ? stored : nil
        } else {
            timerMinutes = Self.defaultTimerMinutes
        }
        fadeSeconds = defaults.object(forKey: Keys.fadeSeconds) as? Int ?? Self.defaultFadeSeconds
        goalMinutes = defaults.object(forKey: Keys.goalMinutes) as? Int ?? Self.defaultGoalMinutes
        favorites = Set(defaults.stringArray(forKey: Keys.favorites) ?? [])
    }

    func answer(_ questionID: String) -> String? {
        answers[questionID]
    }

    /// The ids picked on a multi-select question.
    func choices(_ questionID: String) -> Set<String> {
        Set((answers[questionID] ?? "").split(separator: ",").map(String.init))
    }

    func isFavorite(_ id: SoundID) -> Bool {
        favorites.contains(id.rawValue)
    }

    func toggleFavorite(_ id: SoundID) {
        if favorites.contains(id.rawValue) {
            favorites.remove(id.rawValue)
        } else {
            favorites.insert(id.rawValue)
        }
    }

    /// True when this sound can play: free, or the person subscribes.
    func canPlay(_ sound: Sound) -> Bool {
        entitled || sound.isFree
    }

    /// The next fade-out length in the cycle.
    func cycleFade() {
        let index = Self.fadeOptions.firstIndex(of: fadeSeconds) ?? 0
        fadeSeconds = Self.fadeOptions[(index + 1) % Self.fadeOptions.count]
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        answers = [:]
        entitled = false
        paywallDismissed = false
        tourDone = false
        timerMinutes = Self.defaultTimerMinutes
        fadeSeconds = Self.defaultFadeSeconds
        goalMinutes = Self.defaultGoalMinutes
        favorites = []
        tab = .home
        soundsFilter = nil
        presentsPaywall = false
        presentsMixer = false
        presentsProfile = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let paywallDismissed = "app.paywallDismissed"
        static let tourDone = "app.tourDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let timerMinutes = "app.timerMinutes"
        static let fadeSeconds = "app.fadeSeconds"
        static let goalMinutes = "app.goalMinutes"
        static let favorites = "app.favorites"
    }
}
