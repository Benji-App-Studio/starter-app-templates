import Foundation

/// Everything a screen needs about one budget month.
nonisolated struct PeriodSummary: Sendable {
    let period: BudgetPeriod
    /// Limit per category as the person set it for a whole month; 0 or missing means no limit.
    let monthlyLimits: [String: Int]
    let monthlyBudgetCents: Int
    /// What this month gets (see `PeriodBudget`): prorated in the month the person started in.
    let limits: [String: Int]
    let budgetCents: Int
    let firstDayIndex: Int
    let spentByCategory: [String: Int]
    /// Spend per day of the period, index 0 = first day. Feeds the runway.
    let spentByDay: [Int]
    let spentCents: Int
    let expenseCount: Int

    init(period: BudgetPeriod, records: [some SpendRecord], limits monthly: [CategoryLimit], startedAt: Date?) {
        let budget = PeriodBudget(period: period, startedAt: startedAt, monthlyLimits: monthly)
        var byCategory = Dictionary(uniqueKeysWithValues: SpendingCategory.all.map { ($0.id, 0) })
        var byDay = Array(repeating: 0, count: max(1, period.days))
        var spent = 0
        var count = 0
        for record in records where period.contains(record.spentAt) {
            byCategory[record.categoryID, default: 0] += record.amountCents
            byDay[period.dayIndex(of: record.spentAt)] += record.amountCents
            spent += record.amountCents
            count += 1
        }

        self.period = period
        monthlyLimits = Dictionary(monthly.map { ($0.categoryID, $0.limitCents) }, uniquingKeysWith: { _, last in last })
        monthlyBudgetCents = monthly.reduce(0) { $0 + $1.limitCents }
        limits = budget.limits
        budgetCents = budget.budgetCents
        firstDayIndex = budget.firstDayIndex
        spentByCategory = byCategory
        spentByDay = byDay
        spentCents = spent
        expenseCount = count
    }

    /// Days the budget covers: the whole month, or from the onboarding day in the starting month.
    var coveredDays: Int { max(1, max(1, period.days) - firstDayIndex) }

    /// What a covered day can take for the month to land on budget (the runway's dotted line).
    var dailyPlanCents: Int { budgetCents / coveredDays }

    /// Share of the month's budget that should be used by the end of the day `now` falls on, 0...1.
    /// It places the pace mark on the Budgets ring and meters.
    func plannedShare(at now: Date) -> Double {
        guard now >= period.start else { return 0 }
        guard now < period.end else { return 1 }
        let elapsed = period.dayIndex(of: now) + 1 - firstDayIndex
        return min(1, max(0, Double(elapsed) / Double(coveredDays)))
    }
}
