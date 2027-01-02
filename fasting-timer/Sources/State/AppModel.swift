import Observation
import SwiftUI

/// The small persisted state the root view routes on, and the answers. Fasts, meals and weights live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by `Profile.Key`. Answers with more than one choice are comma separated.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The paywall is soft: once closed it does not come back on launch.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    /// A code that was accepted under "I have a code". It opens the price in `PaywallConfig.offer`.
    var redeemedCode: String? { didSet { defaults.set(redeemedCode, forKey: Keys.redeemedCode) } }
    /// The big time on the table is what is left, not what has passed.
    var showsLeft: Bool { didSet { defaults.set(showsLeft, forKey: Keys.showsLeft) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }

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
        redeemedCode = defaults.string(forKey: Keys.redeemedCode)
        showsLeft = defaults.bool(forKey: Keys.showsLeft)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
    }

    func setAnswer(_ value: String?, for key: String) {
        answers[key] = value
    }

    /// Everything the person told the app, and the look. What was bought belongs to the App Store account and stays.
    func forget() {
        answers = [:]
        redeemedCode = nil
        appearance = .system
        showsLeft = false
        defaults.removeObject(forKey: Keys.oldOffer)
    }

    /// Back to first launch.
    func reset() {
        forget()
        paywallDismissed = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let paywallDismissed = "app.paywallDismissed"
        /// A clock that an older version ran for its offer.
        static let oldOffer = "app.offerDeadline"
        static let showsLeft = "table.showsLeft"
        static let redeemedCode = "app.redeemedCode"
        static let appearance = "app.appearance"
    }
}
