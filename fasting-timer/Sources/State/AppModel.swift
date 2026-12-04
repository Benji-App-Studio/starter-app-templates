import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers and the app's
/// navigation (tab, paywall sheet). Feature data lives in SwiftData.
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
    /// The paywall is soft: once closed it does not come back on launch.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    /// When the one-time offer shown after the paywall runs out; the reward card on Today counts down to it.
    var offerDeadline: Date? { didSet { defaults.set(offerDeadline, forKey: Keys.offerDeadline) } }
    /// An invite code accepted on the "Got an invite code?" step.
    var redeemedCode: String? { didSet { defaults.set(redeemedCode, forKey: Keys.redeemedCode) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }

    /// Navigation inside the app. Not persisted.
    var tab: AppTab = .today
    /// A paywall opened from inside the app (a locked plan, the reward card).
    var presentedPaywall: PaywallEntry?

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled || paywallDismissed ? .app : .paywall
    }

    var profile: Profile { Profile(answers: answers) }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        offerDeadline = defaults.object(forKey: Keys.offerDeadline) as? Date
        redeemedCode = defaults.string(forKey: Keys.redeemedCode)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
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

    /// Locked features open the plans; the reward card opens the offer while it runs.
    func presentPaywall(_ entry: PaywallEntry = .plans) {
        guard !entitled else { return }
        presentedPaywall = entry
    }

    var offerIsLive: Bool {
        guard !entitled, let offerDeadline else { return false }
        return offerDeadline > .now
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        answers = [:]
        entitled = false
        paywallDismissed = false
        offerDeadline = nil
        redeemedCode = nil
        tab = .today
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let paywallDismissed = "app.paywallDismissed"
        static let offerDeadline = "app.offerDeadline"
        static let redeemedCode = "app.redeemedCode"
        static let appearance = "app.appearance"
    }
}
