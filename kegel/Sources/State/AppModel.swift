import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus the onboarding answers, the reminder and
/// the offer clock. Sessions and progress live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding question id. Multi-select answers are joined with commas.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The soft paywall and its special offer were closed once; the app opens straight away after.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var reminder: KegelReminder { didSet { reminder.save(to: defaults) } }
    /// When the special offer clock started. It runs for `OfferConfig.duration` and then hides.
    var offerStarted: Date? { didSet { defaults.set(offerStarted, forKey: Keys.offerStarted) } }
    /// Seconds of rest between sets in every routine, one of `restChoices`.
    var restSeconds: Int { didSet { defaults.set(restSeconds, forKey: Keys.restSeconds) } }
    /// Whether the player taps on each squeeze and release.
    var haptics: Bool { didSet { defaults.set(haptics, forKey: Keys.haptics) } }
    /// Article ids bookmarked on the Learn tab.
    var savedArticles: Set<String> { didSet { defaults.set(Array(savedArticles).sorted(), forKey: Keys.savedArticles) } }
    /// The upgrade sheet shown over the app (locked plan steps, Settings, the offer badge).
    var presentedPaywall: PaywallEntry?

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled || paywallDismissed ? .app : .paywall
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .dark
        reminder = KegelReminder(defaults: defaults)
        offerStarted = defaults.object(forKey: Keys.offerStarted) as? Date
        restSeconds = defaults.object(forKey: Keys.restSeconds) as? Int ?? Self.defaultRest
        haptics = defaults.object(forKey: Keys.haptics) as? Bool ?? true
        savedArticles = Set(defaults.stringArray(forKey: Keys.savedArticles) ?? [])
    }

    /// The rest lengths Exercise settings offers, in seconds.
    static let restChoices = [5, 10, 15, 20, 25]
    static let defaultRest = 10

    func toggleSaved(_ articleID: String) {
        if savedArticles.contains(articleID) { savedArticles.remove(articleID) } else { savedArticles.insert(articleID) }
    }

    func answer(_ questionID: String) -> String? {
        answers[questionID]
    }

    /// When the offer runs out, or nil if it has not started.
    var offerDeadline: Date? {
        offerStarted.map { $0.addingTimeInterval(OfferConfig.duration) }
    }

    /// True while the offer clock is running and the person is not subscribed.
    func offerIsLive(at date: Date = .now) -> Bool {
        guard !entitled, let offerDeadline else { return false }
        return date < offerDeadline
    }

    func startOfferIfNeeded() {
        if offerStarted == nil { offerStarted = .now }
    }

    /// Opens the upgrade sheet: the offer while it runs, the plans otherwise.
    func showUpgrade() {
        presentedPaywall = offerIsLive() ? .offer : .plans
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        answers = [:]
        entitled = false
        paywallDismissed = false
        offerStarted = nil
        reminder = KegelReminder()
        restSeconds = Self.defaultRest
        haptics = true
        savedArticles = []
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let paywallDismissed = "app.paywallDismissed"
        static let appearance = "app.appearance"
        static let offerStarted = "app.offerStarted"
        static let restSeconds = "app.restSeconds"
        static let haptics = "app.haptics"
        static let savedArticles = "app.savedArticles"
    }
}
