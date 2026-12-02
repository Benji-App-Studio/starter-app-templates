import Foundation

/// What one budget month cost.
struct PeriodTotal: Identifiable {
    var id: Date { period.start }
    let period: BudgetPeriod
    let spentCents: Int
}
