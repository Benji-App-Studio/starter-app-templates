import Foundation

/// The overall budget for a period: the sum of category limits, or the amount typed in the
/// Budget screen, plus last period's leftover when Carry Over is on.
struct BudgetMath {
    let total: Double
    let carried: Double
    let spent: Double

    var available: Double { total + carried }
    var left: Double { available - spent }
    var fraction: Double { available > 0 ? spent / available : 0 }
    var isOver: Bool { spent > available && available > 0 }

    static func base(categories: [Category], auto: Bool, manual: Double) -> Double {
        auto ? categories.filter { $0.kind == .expense }.compactMap(\.limit).reduce(0, +) : manual
    }

    init(categories: [Category], entries: [Entry], period: Period, rules: Period.Rules,
         auto: Bool, manual: Double, carryOver: Bool) {
        total = Self.base(categories: categories, auto: auto, manual: manual)
        spent = PeriodTotals(entries: entries, period: period).expenses
        if carryOver, total > 0 {
            let previous = period.shifted(by: -1, rules: rules)
            let previousSpent = PeriodTotals(entries: entries, period: previous).expenses
            let hasHistory = entries.contains { $0.date < period.start }
            carried = hasHistory ? total - previousSpent : 0
        } else {
            carried = 0
        }
    }
}
