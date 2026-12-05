import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding profile and the
/// appearance. Feed choices live in `FeedSettings`; saved affirmations live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, widgets, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The paywall is soft: once closed it does not come back on launch.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    /// The two widget pages shown once after the paywall.
    var widgetTourDone: Bool { didSet { defaults.set(widgetTourDone, forKey: Keys.widgetTourDone) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var profile: Profile { didSet { save(profile) } }

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        if !entitled && !paywallDismissed { return .paywall }
        return widgetTourDone ? .app : .widgets
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        widgetTourDone = defaults.bool(forKey: Keys.widgetTourDone)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        profile = defaults.data(forKey: Keys.profile)
            .flatMap { try? JSONDecoder().decode(Profile.self, from: $0) } ?? Profile()
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        profile = Profile()
        entitled = false
        paywallDismissed = false
        widgetTourDone = false
        onboardingDone = false
    }

    private func save(_ profile: Profile) {
        defaults.set(try? JSONEncoder().encode(profile), forKey: Keys.profile)
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let entitled = "app.entitled"
        static let paywallDismissed = "app.paywallDismissed"
        static let widgetTourDone = "app.widgetTourDone"
        static let appearance = "app.appearance"
        static let profile = "app.profile"
    }
}

enum Appearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
