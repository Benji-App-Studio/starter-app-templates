import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers, preferences and
/// what is open right now. Records and lists live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The soft paywall after onboarding was closed; the app opens straight away after.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var region: Region { didSet { defaults.set(region.rawValue, forKey: Keys.region) } }
    var goals: [Goal] { didSet { defaults.set(goals.map(\.rawValue), forKey: Keys.goals) } }
    /// Shown on the doctor report, optional.
    var profileName: String { didSet { defaults.set(profileName, forKey: Keys.profileName) } }
    /// Answers to the two "To know you better" questions on Home, keyed by question id.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    var hiddenSteps: Set<LogStep> { didSet { defaults.set(hiddenSteps.map(\.rawValue), forKey: Keys.hiddenSteps) } }
    var hiddenHomeCards: Set<HomeCard> {
        didSet { defaults.set(hiddenHomeCards.map(\.rawValue), forKey: Keys.hiddenHomeCards) }
    }
    var reminders: ReminderSettings { didSet { reminders.save(to: defaults) } }
    /// Journey checklist marks that are not visible in the data.
    var viewedReports: Bool { didSet { defaults.set(viewedReports, forKey: Keys.viewedReports) } }
    var madeReport: Bool { didSet { defaults.set(madeReport, forKey: Keys.madeReport) } }
    /// Discover lessons read, by lesson id.
    var doneLessons: Set<String> { didSet { defaults.set(Array(doneLessons), forKey: Keys.doneLessons) } }

    /// The upgrade sheet over the app (locked cards, Profile, Discover).
    var showsUpgrade = false
    /// The "Welcome to Plus" moment right after buying.
    var showsPlusWelcome = false
    /// The log flow, when open.
    var logRequest: LogRequest?
    var tab: AppTab = .home

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled || paywallDismissed ? .app : .paywall
    }

    var visibleSteps: [LogStep] {
        LogStep.allCases.filter { !hiddenSteps.contains($0) }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .dark
        region = Region(rawValue: defaults.string(forKey: Keys.region) ?? "") ?? .northAmerica
        goals = (defaults.stringArray(forKey: Keys.goals) ?? []).compactMap(Goal.init(rawValue:))
        profileName = defaults.string(forKey: Keys.profileName) ?? ""
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        hiddenSteps = Set((defaults.stringArray(forKey: Keys.hiddenSteps) ?? []).compactMap(LogStep.init(rawValue:)))
        hiddenHomeCards = Set((defaults.stringArray(forKey: Keys.hiddenHomeCards) ?? []).compactMap(HomeCard.init(rawValue:)))
        reminders = ReminderSettings(defaults: defaults)
        viewedReports = defaults.bool(forKey: Keys.viewedReports)
        madeReport = defaults.bool(forKey: Keys.madeReport)
        doneLessons = Set(defaults.stringArray(forKey: Keys.doneLessons) ?? [])
    }

    func startLog(_ request: LogRequest = LogRequest()) {
        logRequest = request
    }

    /// Opens Plus: the upgrade sheet, unless it is already unlocked.
    func showUpgrade() {
        guard !entitled else { return }
        showsUpgrade = true
    }

    /// Back to first launch. Used by "Reset app" and "Delete all data".
    func reset() {
        entitled = false
        paywallDismissed = false
        region = .northAmerica
        goals = []
        profileName = ""
        answers = [:]
        hiddenSteps = []
        hiddenHomeCards = []
        reminders = ReminderSettings()
        viewedReports = false
        madeReport = false
        doneLessons = []
        logRequest = nil
        tab = .home
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let entitled = "app.entitled"
        static let paywallDismissed = "app.paywallDismissed"
        static let appearance = "app.appearance"
        static let region = "app.region"
        static let goals = "app.goals"
        static let profileName = "app.profileName"
        static let answers = "app.answers"
        static let hiddenSteps = "app.hiddenSteps"
        static let hiddenHomeCards = "app.hiddenHomeCards"
        static let viewedReports = "app.viewedReports"
        static let madeReport = "app.madeReport"
        static let doneLessons = "app.doneLessons"
    }
}
