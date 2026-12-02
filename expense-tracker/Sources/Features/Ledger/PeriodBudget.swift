import Foundation

/// The budget one month gets. The month the person finished onboarding in only covers the days from
/// that day on, so every limit is scaled to those days; months before and after get the full limits.
/// Today, Budgets and Report all read this, so the three screens show the same numbers.
nonisolated struct PeriodBudget: Hashable, Sendable {
    /// Zero-based first day the budget covers: the onboarding day in the starting month, otherwise 0.
    let firstDayIndex: Int
    /// Limit per category id for this month, scaled to the covered days.
    let limits: [String: Int]
    let budgetCents: Int

    init(period: BudgetPeriod, startedAt: Date?, monthlyLimits: [CategoryLimit]) {
        let monthlyCents = monthlyLimits.reduce(0) { $0 + $1.limitCents }
        var first = 0
        if let startedAt, startedAt > period.start, startedAt < period.end {
            first = period.dayIndex(of: startedAt)
        }
        firstDayIndex = first

        guard first > 0 else {
            limits = Dictionary(monthlyLimits.map { ($0.categoryID, $0.limitCents) }, uniquingKeysWith: { _, last in last })
            budgetCents = monthlyCents
            return
        }

        let days = Double(period.days)
        let share = (days - Double(first)) / days
        let total = Int(BudgetPlan.roundHalfUp(Double(monthlyCents) * share))

        // Rounding each limit alone drifts a few cents from the total; the leftover cents go to the
        // limits with the largest fractions (ties keep category order), so rows and ring add up exactly.
        var scaled = monthlyLimits.map { limit in
            let exact = Double(limit.limitCents) * share
            return (id: limit.categoryID, cents: Int(exact.rounded(.down)), fraction: exact - exact.rounded(.down))
        }
        var leftover = total - scaled.reduce(0) { $0 + $1.cents }
        let order = scaled.indices.sorted { lhs, rhs in
            scaled[lhs].fraction != scaled[rhs].fraction ? scaled[lhs].fraction > scaled[rhs].fraction : lhs < rhs
        }
        for index in order where leftover > 0 && scaled[index].fraction > 0 {
            scaled[index].cents += 1
            leftover -= 1
        }

        limits = Dictionary(scaled.map { ($0.id, $0.cents) }, uniquingKeysWith: { _, last in last })
        budgetCents = total
    }
}
