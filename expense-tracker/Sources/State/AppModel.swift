import Observation
import SwiftUI

/// Persisted app state: where the person is in the flow, onboarding answers, entitlement and every
/// setting the Budget and Settings screens change. Transactions, accounts and categories live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// The soft paywall after onboarding is shown once; closing it lets the person into the free app.
    var paywallSeen: Bool { didSet { defaults.set(paywallSeen, forKey: Keys.paywallSeen) } }
    /// Keyed by onboarding question id; multi-choice questions keep every pick.
    var answers: [String: [String]] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var currency: String { didSet { defaults.set(currency, forKey: Keys.currency) } }
    var frequency: BudgetFrequency { didSet { defaults.set(frequency.rawValue, forKey: Keys.frequency) } }
    var showsOverallBar: Bool { didSet { defaults.set(showsOverallBar, forKey: Keys.showsOverallBar) } }
    /// When on, the overall budget is the sum of the category limits.
    var autoBudget: Bool { didSet { defaults.set(autoBudget, forKey: Keys.autoBudget) } }
    var manualBudget: Double { didSet { defaults.set(manualBudget, forKey: Keys.manualBudget) } }
    var carryOver: Bool { didSet { defaults.set(carryOver, forKey: Keys.carryOver) } }
    var monthStartDay: Int { didSet { defaults.set(monthStartDay, forKey: Keys.monthStartDay) } }
    var firstWeekday: Int { didSet { defaults.set(firstWeekday, forKey: Keys.firstWeekday) } }
    var paidByDefault: Bool { didSet { defaults.set(paidByDefault, forKey: Keys.paidByDefault) } }
    var haptics: Bool { didSet { defaults.set(haptics, forKey: Keys.haptics) } }
    var decimals: Bool { didSet { defaults.set(decimals, forKey: Keys.decimals) } }
    var defaultAccountID: String? { didSet { defaults.set(defaultAccountID, forKey: Keys.defaultAccountID) } }
    /// Set once the "Set Category Budgets" card on Home is answered.
    var budgetPromptAnswered: Bool { didSet { defaults.set(budgetPromptAnswered, forKey: Keys.budgetPromptAnswered) } }
    /// Transactions saved so far; the review prompt waits for a few.
    /// Bumps each time a transaction is saved, new or edited, so RootView can play the success
    /// haptic after the editor sheet has gone. Not persisted.
    var loggedTick = 0
    var savedCount: Int { didSet { defaults.set(savedCount, forKey: Keys.savedCount) } }
    /// Set once the onboarding "save for" pick has become a goal account, so it is made only once.
    var goalAccountSeeded: Bool { didSet { defaults.set(goalAccountSeeded, forKey: Keys.goalAccountSeeded) } }

    /// Shows the paywall as a sheet from anywhere in the app (premium card, a locked feature).
    var presentsPaywall = false

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled || paywallSeen ? .app : .paywall
    }

    var rules: Period.Rules { Period.Rules(monthStartDay: monthStartDay, firstWeekday: firstWeekday) }

    func period(at date: Date = .now) -> Period {
        Period.containing(date, frequency: frequency, rules: rules)
    }

    func money(_ value: Double, signed: Bool = false) -> String {
        Money.format(value, code: currency, decimals: decimals, signed: signed)
    }

    /// Opens the paywall when the free tier stops here. Returns true when the feature may be used.
    func unlocks(_ allowedForFree: Bool = false) -> Bool {
        if entitled || allowedForFree { return true }
        presentsPaywall = true
        return false
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        paywallSeen = defaults.bool(forKey: Keys.paywallSeen)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: [String]] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        currency = defaults.string(forKey: Keys.currency) ?? Locale.current.currency?.identifier ?? "USD"
        frequency = BudgetFrequency(rawValue: defaults.string(forKey: Keys.frequency) ?? "") ?? .month
        showsOverallBar = defaults.object(forKey: Keys.showsOverallBar) as? Bool ?? true
        autoBudget = defaults.object(forKey: Keys.autoBudget) as? Bool ?? true
        manualBudget = defaults.double(forKey: Keys.manualBudget)
        carryOver = defaults.bool(forKey: Keys.carryOver)
        monthStartDay = defaults.object(forKey: Keys.monthStartDay) as? Int ?? 1
        firstWeekday = defaults.object(forKey: Keys.firstWeekday) as? Int ?? Calendar.current.firstWeekday
        paidByDefault = defaults.object(forKey: Keys.paidByDefault) as? Bool ?? true
        haptics = defaults.object(forKey: Keys.haptics) as? Bool ?? true
        decimals = defaults.object(forKey: Keys.decimals) as? Bool ?? true
        defaultAccountID = defaults.string(forKey: Keys.defaultAccountID)
        budgetPromptAnswered = defaults.bool(forKey: Keys.budgetPromptAnswered)
        savedCount = defaults.integer(forKey: Keys.savedCount)
        goalAccountSeeded = defaults.bool(forKey: Keys.goalAccountSeeded)
    }

    /// Back to first launch: answers, settings and entitlement. Data is cleared by the caller.
    func reset() {
        for key in Keys.all { defaults.removeObject(forKey: key) }
        let fresh = AppModel(defaults: defaults)
        answers = fresh.answers
        entitled = false
        appearance = fresh.appearance
        currency = fresh.currency
        frequency = fresh.frequency
        showsOverallBar = fresh.showsOverallBar
        autoBudget = fresh.autoBudget
        manualBudget = 0
        carryOver = false
        monthStartDay = 1
        firstWeekday = fresh.firstWeekday
        paidByDefault = true
        haptics = true
        decimals = true
        defaultAccountID = nil
        budgetPromptAnswered = false
        savedCount = 0
        goalAccountSeeded = false
        paywallSeen = false
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let paywallSeen = "app.paywallSeen"
        static let answers = "app.answers.v2"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let currency = "budget.currency"
        static let frequency = "budget.frequency"
        static let showsOverallBar = "budget.showsOverallBar"
        static let autoBudget = "budget.auto"
        static let manualBudget = "budget.manual"
        static let carryOver = "budget.carryOver"
        static let monthStartDay = "budget.monthStartDay"
        static let firstWeekday = "budget.firstWeekday"
        static let paidByDefault = "entry.paidByDefault"
        static let haptics = "app.haptics"
        static let decimals = "app.decimals"
        static let defaultAccountID = "entry.defaultAccount"
        static let budgetPromptAnswered = "home.budgetPromptAnswered"
        static let savedCount = "entry.savedCount"
        static let goalAccountSeeded = "accounts.goalSeeded"

        static let all = [onboardingDone, paywallSeen, answers, entitled, appearance, currency, frequency,
                          showsOverallBar, autoBudget, manualBudget, carryOver, monthStartDay, firstWeekday,
                          paidByDefault, haptics, decimals, defaultAccountID, budgetPromptAnswered, savedCount,
                          goalAccountSeeded]
    }
}
