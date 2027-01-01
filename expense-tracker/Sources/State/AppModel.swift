import Observation
import SwiftUI

/// Persisted app state: where the person is in the flow, onboarding answers, entitlement and every
/// setting the budget and Settings screens change. Entries, accounts and categories live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// The soft paywall after onboarding is shown once; closing it lets the person into the free app.
    var paywallSeen: Bool { didSet { defaults.set(paywallSeen, forKey: Keys.paywallSeen) } }
    /// First-run answers that are kept: `saveFor`, the goal someone picked.
    var answers: [String: [String]] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }
    var currency: String { didSet { defaults.set(currency, forKey: Keys.currency) } }
    var frequency: BudgetFrequency { didSet { defaults.set(frequency.rawValue, forKey: Keys.frequency) } }
    /// When on, the money for a period is the sum of the envelopes. Off, it is `manualBudget`, and the
    /// envelopes are filled from it.
    var autoBudget: Bool { didSet { defaults.set(autoBudget, forKey: Keys.autoBudget) } }
    var manualBudget: Double { didSet { defaults.set(manualBudget, forKey: Keys.manualBudget) } }
    var carryOver: Bool { didSet { defaults.set(carryOver, forKey: Keys.carryOver) } }
    var monthStartDay: Int { didSet { defaults.set(monthStartDay, forKey: Keys.monthStartDay) } }
    var firstWeekday: Int { didSet { defaults.set(firstWeekday, forKey: Keys.firstWeekday) } }
    /// Starts two-week periods one week later, so they fit the payday.
    var shiftsFortnight: Bool { didSet { defaults.set(shiftsFortnight, forKey: Keys.shiftsFortnight) } }
    var paidByDefault: Bool { didSet { defaults.set(paidByDefault, forKey: Keys.paidByDefault) } }
    var haptics: Bool { didSet { defaults.set(haptics, forKey: Keys.haptics) } }
    var decimals: Bool { didSet { defaults.set(decimals, forKey: Keys.decimals) } }
    var defaultAccountID: String? { didSet { defaults.set(defaultAccountID, forKey: Keys.defaultAccountID) } }
    /// The first day of the period that was open last, with the rule it was made by. A later period by
    /// the same rule brings the page that fills the envelopes again.
    private var lastPeriod: String? { didSet { defaults.set(lastPeriod, forKey: Keys.lastPeriod) } }
    /// Entries saved so far; the review prompt waits for a few.
    var savedCount: Int { didSet { defaults.set(savedCount, forKey: Keys.savedCount) } }

    /// What someone wanted when a locked thing stopped them. RootView shows the price page for it.
    var paywallRequest: PremiumFeature?
    /// Today, renewed at midnight and when the app comes back, so every period is the right one.
    private(set) var today = Date.now
    /// The entry editor, opened from the bar, an envelope or a list.
    var entrySheet: EntrySheet?
    /// The entry that was just saved, for the note that flies out of its envelope.
    var flight: NoteFlight?
    /// Counts up each time everything is deleted, so open pages of deleted rows close.
    private(set) var dataGeneration = 0

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return entitled || paywallSeen ? .app : .paywall
    }

    var rules: Period.Rules {
        Period.Rules(monthStartDay: monthStartDay, firstWeekday: firstWeekday, shiftsFortnight: shiftsFortnight)
    }

    var boardOptions: Board.Options {
        Board.Options(pool: autoBudget || manualBudget <= 0 ? nil : manualBudget, carriesOver: carryOver)
    }

    /// The period that is `offset` steps away from the open one.
    func period(offset: Int = 0) -> Period {
        Period.containing(today, frequency: frequency, rules: rules).shifted(by: offset, rules: rules)
    }

    func renewToday() {
        if !Calendar.current.isDate(today, inSameDayAs: .now) { today = .now }
    }

    /// True once at the start of each new period. The first call, and a call after someone changed the
    /// length of a period, only remember where we are.
    func enterPeriod() -> Bool {
        let period = period()
        let rule = "\(frequency.rawValue).\(monthStartDay).\(firstWeekday).\(shiftsFortnight)"
        // A day on the calendar, not a moment, so a flight to another time zone is not a new period.
        let day = Calendar.current.dateComponents([.year, .month, .day], from: period.start)
        let start = (day.year ?? 0) * 10_000 + (day.month ?? 0) * 100 + (day.day ?? 0)
        let old = lastPeriod?.split(separator: "|")
        lastPeriod = "\(start)|\(rule)"
        guard let old, old.count == 2, old[1] == rule, let before = Int(old[0]) else { return false }
        return before < start && frequency != .day
    }

    func didDeleteData() {
        defaultAccountID = nil
        dataGeneration += 1
    }

    func money(_ value: Double, signed: Bool = false) -> String {
        Money.format(value, code: currency, decimals: decimals, signed: signed)
    }

    /// Another account is free up to the limit of the free tier.
    func canAddAccount(count: Int) -> Bool { entitled || count < FreeTier.accountLimit }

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
        autoBudget = defaults.object(forKey: Keys.autoBudget) as? Bool ?? true
        manualBudget = defaults.double(forKey: Keys.manualBudget)
        carryOver = defaults.bool(forKey: Keys.carryOver)
        monthStartDay = defaults.object(forKey: Keys.monthStartDay) as? Int ?? 1
        firstWeekday = defaults.object(forKey: Keys.firstWeekday) as? Int ?? Calendar.current.firstWeekday
        paidByDefault = defaults.object(forKey: Keys.paidByDefault) as? Bool ?? true
        haptics = defaults.object(forKey: Keys.haptics) as? Bool ?? true
        decimals = defaults.object(forKey: Keys.decimals) as? Bool ?? true
        defaultAccountID = defaults.string(forKey: Keys.defaultAccountID)
        shiftsFortnight = defaults.bool(forKey: Keys.shiftsFortnight)
        lastPeriod = defaults.string(forKey: Keys.lastPeriod)
        savedCount = defaults.integer(forKey: Keys.savedCount)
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
        autoBudget = fresh.autoBudget
        manualBudget = 0
        carryOver = false
        monthStartDay = 1
        firstWeekday = fresh.firstWeekday
        paidByDefault = true
        haptics = true
        decimals = true
        defaultAccountID = nil
        shiftsFortnight = false
        lastPeriod = nil
        savedCount = 0
        dataGeneration += 1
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
        static let autoBudget = "budget.auto"
        static let manualBudget = "budget.manual"
        static let carryOver = "budget.carryOver"
        static let monthStartDay = "budget.monthStartDay"
        static let firstWeekday = "budget.firstWeekday"
        static let paidByDefault = "entry.paidByDefault"
        static let haptics = "app.haptics"
        static let decimals = "app.decimals"
        static let defaultAccountID = "entry.defaultAccount"
        static let shiftsFortnight = "budget.shiftsFortnight"
        static let lastPeriod = "budget.lastPeriod"
        static let savedCount = "entry.savedCount"

        static let all = [onboardingDone, paywallSeen, answers, entitled, appearance, currency, frequency,
                          autoBudget, manualBudget, carryOver, monthStartDay, firstWeekday,
                          paidByDefault, haptics, decimals, defaultAccountID, shiftsFortnight, lastPeriod, savedCount]
    }
}
