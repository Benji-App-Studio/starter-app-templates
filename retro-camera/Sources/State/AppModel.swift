import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus a few preferences.
/// Photos, collages and mixes live in SwiftData and files, never here.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The paywall is soft: once closed it stays out of the way; locked films open it again.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    /// The person asked to be reminded before the free trial ends.
    var wantsTrialReminder: Bool { didSet { defaults.set(wantsTrialReminder, forKey: Keys.wantsTrialReminder) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// Film ids marked with the heart.
    var favoriteFilms: [String] { didSet { defaults.set(favoriteFilms, forKey: Keys.favoriteFilms) } }
    /// The camera body last used, so the camera opens where it was left.
    var cameraBody: String { didSet { defaults.set(cameraBody, forKey: Keys.cameraBody) } }

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        if !entitled && !paywallDismissed { return .paywall }
        return .app
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        wantsTrialReminder = defaults.bool(forKey: Keys.wantsTrialReminder)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        favoriteFilms = defaults.stringArray(forKey: Keys.favoriteFilms) ?? []
        cameraBody = defaults.string(forKey: Keys.cameraBody) ?? CameraBody.pocket.rawValue
    }

    func isFavorite(_ filmID: String) -> Bool {
        favoriteFilms.contains(filmID)
    }

    func toggleFavorite(_ filmID: String) {
        if let index = favoriteFilms.firstIndex(of: filmID) {
            favoriteFilms.remove(at: index)
        } else {
            favoriteFilms.append(filmID)
        }
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        entitled = false
        paywallDismissed = false
        wantsTrialReminder = false
        favoriteFilms = []
        cameraBody = CameraBody.pocket.rawValue
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let entitled = "app.entitled"
        static let paywallDismissed = "app.paywallDismissed"
        static let wantsTrialReminder = "app.wantsTrialReminder"
        static let appearance = "app.appearance"
        static let favoriteFilms = "app.favoriteFilms"
        static let cameraBody = "app.cameraBody"
    }
}
