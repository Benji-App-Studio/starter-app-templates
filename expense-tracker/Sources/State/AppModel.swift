import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers and the few settings
/// the budget reads (currency, reset day, start date). Expenses and limits live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Keyed by the onboarding question id: `budget`, `topCategory`, `payday`.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var currency: String { didSet { defaults.set(currency, forKey: Keys.currency) } }
    /// Day of the month the budget resets on, chosen in Settings. Unset follows the payday answer.
    var periodStartDay: Int? { didSet { defaults.set(periodStartDay, forKey: Keys.periodStartDay) } }
    /// When onboarding finished. The month the person starts in only gets the days that are left,
    /// so day one mid-month is not the whole month's budget spread over four days.
    var startedAt: Date? { didSet { defaults.set(startedAt, forKey: Keys.startedAt) } }

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled ? .app : .paywall
    }

    /// The starting budget the answers describe.
    var plan: BudgetPlan { BudgetPlan(answers: answers) }

    var startDay: Int { periodStartDay ?? plan.startDay }

    /// The budget month that contains `date`.
    func period(at date: Date = .now) -> BudgetPeriod {
        BudgetPeriod.containing(date, startDay: startDay)
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        currency = defaults.string(forKey: Keys.currency) ?? "USD"
        periodStartDay = defaults.object(forKey: Keys.periodStartDay) as? Int
        startedAt = defaults.object(forKey: Keys.startedAt) as? Date
    }

    func answer(_ questionID: String) -> String? {
        answers[questionID]
    }

    /// Back to first launch: answers, settings and entitlement. Data is cleared by the caller.
    func reset() {
        answers = [:]
        entitled = false
        currency = "USD"
        periodStartDay = nil
        startedAt = nil
        appearance = .system
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let currency = "ledger.currency"
        static let periodStartDay = "ledger.periodStartDay"
        static let startedAt = "ledger.startedAt"
    }
}
