import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers and the app's
/// navigation (tab, paywall sheet). Training records, walks, events and moments live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding step id. Multi-choice answers are comma separated.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The paywall is soft: once closed (or bought) the setup after onboarding does not come back.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// Walk distances in kilometres or miles.
    var usesKilometres: Bool { didSet { defaults.set(usesKilometres, forKey: Keys.usesKilometres) } }
    /// Course, command and article ids marked with a heart.
    var favorites: Set<String> { didSet { defaults.set(Array(favorites), forKey: Keys.favorites) } }
    /// One-time tips: the clicker's "Important tip" and the first look at My plan.
    var clickerTipSeen: Bool { didSet { defaults.set(clickerTipSeen, forKey: Keys.clickerTipSeen) } }
    var planTipSeen: Bool { didSet { defaults.set(planTipSeen, forKey: Keys.planTipSeen) } }
    /// Set when the five pledges are taken; the training passport is issued on that day.
    var passportIssued: Date? { didSet { defaults.set(passportIssued, forKey: Keys.passportIssued) } }
    var reminder: TrainingReminder { didSet { reminder.save(to: defaults) } }
    /// The dog's photo, saved as a file next to the app's data.
    private(set) var avatar: Data?

    /// The commands named in onboarding were put on the mastered list; it happens once.
    var knownCommandsSeeded: Bool { didSet { defaults.set(knownCommandsSeeded, forKey: Keys.knownCommandsSeeded) } }

    /// The course stamps that have already come down in the passport.
    var seenStamps: Set<String> { didSet { defaults.set(Array(seenStamps), forKey: Keys.seenStamps) } }

    /// Navigation inside the app. Not persisted.
    var tab: AppTab = .plan
    /// Pages pushed on top of the open tab. The tab bar sinks while there are any.
    var pushedPages = 0
    /// A paywall opened from inside the app (a locked lesson, Settings).
    var presentedPaywall: PaywallEntry?
    /// The dog's profile, opened from the avatar on any tab.
    var showsProfile = false
    /// The profile opens on the passport, right after the pledges.
    var showsPassport = false

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return paywallDismissed ? .app : .paywall
    }

    var dog: DogProfile { DogProfile(answers: answers) }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        usesKilometres = defaults.object(forKey: Keys.usesKilometres) as? Bool
            ?? (Locale.current.measurementSystem != .us)
        favorites = Set(defaults.stringArray(forKey: Keys.favorites) ?? [])
        clickerTipSeen = defaults.bool(forKey: Keys.clickerTipSeen)
        planTipSeen = defaults.bool(forKey: Keys.planTipSeen)
        seenStamps = Set(defaults.stringArray(forKey: Keys.seenStamps) ?? [])
        knownCommandsSeeded = defaults.bool(forKey: Keys.knownCommandsSeeded)
        passportIssued = defaults.object(forKey: Keys.passportIssued) as? Date
        reminder = TrainingReminder(defaults: defaults)
        avatar = AvatarFile.read()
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

    func setAvatar(_ data: Data?) {
        avatar = data
        AvatarFile.write(data)
    }

    func toggleFavorite(_ id: String) {
        if favorites.contains(id) { favorites.remove(id) } else { favorites.insert(id) }
    }

    /// Locked content opens the plans as a sheet.
    func presentPaywall() {
        guard !entitled else { return }
        presentedPaywall = .plans
    }

    /// Back to first launch. "Delete all data" keeps the subscription, which belongs to the Apple ID.
    func reset(keepsSubscription: Bool = false) {
        answers = [:]
        if !keepsSubscription { entitled = false }
        paywallDismissed = false
        favorites = []
        clickerTipSeen = false
        planTipSeen = false
        passportIssued = nil
        knownCommandsSeeded = false
        seenStamps = []
        reminder = TrainingReminder()
        setAvatar(nil)
        tab = .plan
        showsProfile = false
        showsPassport = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let paywallDismissed = "app.paywallDismissed"
        static let appearance = "app.appearance"
        static let usesKilometres = "app.usesKilometres"
        static let favorites = "app.favorites"
        static let clickerTipSeen = "app.clickerTipSeen"
        static let planTipSeen = "app.planTipSeen"
        static let passportIssued = "app.passportIssued"
        static let seenStamps = "app.seenStamps"
        static let knownCommandsSeeded = "app.knownCommandsSeeded"
    }
}
