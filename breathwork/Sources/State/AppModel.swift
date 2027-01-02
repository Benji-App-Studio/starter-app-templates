import Observation
import SwiftUI

/// What the root view routes on, and what lies on the instrument right now. Saved answers are in
/// `Profile`, sessions in SwiftData.
@Observable
final class AppModel {
    enum Screen: Hashable {
        case firstRun, paywall, app
        case player(SessionPlan)
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }

    var tab = AppTab.breathe
    /// The id of the breath or set that was picked; nil is the daily breath.
    var picked: String?
    var playing: SessionPlan?
    /// The start of this day. It changes at midnight and when the app opens again.
    private(set) var today = Calendar.current.startOfDay(for: .now)
    /// A session that just ended: the book punches its hole when it opens.
    var justPunched: BookHole?

    /// The paywall is hard: once the first run is done, nothing past it shows until entitled.
    var screen: Screen {
        if !onboardingDone { return .firstRun }
        // A session that is running ends first, also when the plan ends in the middle of it.
        if let playing { return .player(playing) }
        return entitled ? .app : .paywall
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
    }

    /// What Start plays.
    func plan(for profile: Profile) -> SessionPlan {
        if let picked, let routine = Catalog.routine(picked) { return .routine(routine) }
        let exercise = picked.flatMap { Catalog.exercise($0) } ?? profile.dailyExercise
        return .exercise(exercise, minutes: profile.dailyMinutes)
    }

    /// Puts a breath or a set on the instrument and shows it; nil is the daily breath.
    func pick(_ id: String?) {
        picked = id
        tab = .breathe
    }

    func refreshDay() {
        let day = Calendar.current.startOfDay(for: .now)
        if day != today { today = day }
    }

    /// Back to the first start. Used by "Start over" in test builds.
    func reset() {
        picked = nil
        playing = nil
        tab = .breathe
        appearance = .system
        entitled = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
    }
}
