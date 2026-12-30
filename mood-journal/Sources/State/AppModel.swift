import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers and a few one-time
/// flags. Check-ins, journals, routines and test answers live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// The first paywall was skipped. The app opens; locked tests bring the paywall back.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    /// From onboarding's Create profile step; greets the person on Home and on the paywall button.
    var profileName: String { didSet { defaults.set(profileName, forKey: Keys.profileName) } }
    var ageRange: String? { didSet { defaults.set(ageRange, forKey: Keys.ageRange) } }
    /// Test ids given a thumbs up in onboarding, in the order they were liked. Shown first on Tests.
    var likedTests: [String] { didSet { defaults.set(likedTests, forKey: Keys.likedTests) } }
    /// The "Routines help you grow" tip on Home has been closed.
    var routineTipSeen: Bool { didSet { defaults.set(routineTipSeen, forKey: Keys.routineTipSeen) } }
    /// Starter tasks were added on the first open of the app, so Home never starts empty.
    var startersAdded: Bool { didSet { defaults.set(startersAdded, forKey: Keys.startersAdded) } }
    /// The post-purchase "remind you when your trial ends?" question was answered.
    var trialReminderAsked: Bool { didSet { defaults.set(trialReminderAsked, forKey: Keys.trialReminderAsked) } }
    /// When a free trial was started here; the trial reminder counts from it.
    var trialStartedAt: Date? { didSet { defaults.set(trialStartedAt, forKey: Keys.trialStartedAt) } }
    /// The day the streak screen last showed, so it shows once per day at most.
    var celebratedDay: Date? { didSet { defaults.set(celebratedDay, forKey: Keys.celebratedDay) } }

    /// The start of today. Moves at midnight and when the app comes back, so no screen keeps yesterday.
    private(set) var today = DayMath.start(.now)
    /// The plant stage last shown on Growth; a higher one now grows in front of the person.
    var plantStage: Int { didSet { defaults.set(plantStage, forKey: Keys.plantStage) } }
    /// When the notifications list was last opened; the bell shows a badge for anything newer.
    var inboxSeenAt: Date? { didSet { defaults.set(inboxSeenAt, forKey: Keys.inboxSeenAt) } }

    /// The selected tab. Not persisted: the app opens on Home.
    var tab: AppTab = .home
    /// The paywall as a sheet, raised by a locked test.
    var presentsPaywall = false
    /// The streak screen, raised by the first activity of a day.
    var presentsStreak = false
    /// Pages open above the tabs. The streak waits for them, or its celebration plays where nobody sees it.
    var openCovers = 0
    /// A test to open on the Tests tab (from Home, Growth or a routine task).
    var openTest: String?

    /// Work that empties or changes the whole app. The root runs it once the tide covers the screen, so
    /// nobody sees the pages change under their eyes.
    private(set) var behindTide: (() -> Void)?
    func turnOver(_ work: @escaping () -> Void) { if behindTide == nil { behindTide = work } }
    func finishTurn() {
        behindTide?()
        behindTide = nil
    }

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        if !entitled && !paywallDismissed { return .paywall }
        return .app
    }

    /// The name with a fallback, for greetings.
    var displayName: String {
        let trimmed = profileName.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "Friend" : trimmed
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        profileName = defaults.string(forKey: Keys.profileName) ?? ""
        ageRange = defaults.string(forKey: Keys.ageRange)
        likedTests = defaults.stringArray(forKey: Keys.likedTests) ?? []
        routineTipSeen = defaults.bool(forKey: Keys.routineTipSeen)
        startersAdded = defaults.bool(forKey: Keys.startersAdded)
        trialReminderAsked = defaults.bool(forKey: Keys.trialReminderAsked)
        trialStartedAt = defaults.object(forKey: Keys.trialStartedAt) as? Date
        celebratedDay = defaults.object(forKey: Keys.celebratedDay) as? Date
        inboxSeenAt = defaults.object(forKey: Keys.inboxSeenAt) as? Date
        plantStage = defaults.integer(forKey: Keys.plantStage)
    }

    func refreshToday() {
        let day = DayMath.start(.now)
        if day != today { today = day }
    }

    /// True when this test can be taken now: free, or the person subscribes.
    func canTake(_ test: TestDefinition) -> Bool {
        entitled || test.isFree
    }

    /// Opens a test from anywhere: the Tests tab when it can be taken, the paywall when locked.
    func open(_ test: TestDefinition) {
        if canTake(test) {
            tab = .tests
            openTest = test.id
        } else {
            presentsPaywall = true
        }
    }

    /// Call after anything that counts toward the streak. The first one each day shows the streak screen.
    func recordActivity() {
        let day = DayMath.start(.now)
        guard celebratedDay.map({ !DayMath.isSameDay($0, day) }) ?? true else { return }
        celebratedDay = day
        presentsStreak = true
    }

    /// Back to first launch. Used by Delete all data and the development row in Settings.
    func reset() {
        openCovers = 0
        entitled = false
        paywallDismissed = false
        profileName = ""
        ageRange = nil
        likedTests = []
        routineTipSeen = false
        startersAdded = false
        trialReminderAsked = false
        trialStartedAt = nil
        celebratedDay = nil
        inboxSeenAt = nil
        plantStage = 0
        tab = .home
        presentsPaywall = false
        presentsStreak = false
        openTest = nil
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let paywallDismissed = "app.paywallDismissed"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let profileName = "app.profileName"
        static let ageRange = "app.ageRange"
        static let likedTests = "app.likedTests"
        static let routineTipSeen = "app.routineTipSeen"
        static let startersAdded = "app.startersAdded"
        static let trialReminderAsked = "app.trialReminderAsked"
        static let trialStartedAt = "app.trialStartedAt"
        static let celebratedDay = "app.celebratedDay"
        static let inboxSeenAt = "app.inboxSeenAt"
        static let plantStage = "app.plantStage"
    }
}
