import Foundation

/// The "left today" maths: the daily number, the plan per day and how far ahead or behind it you are.
nonisolated struct Allowance: Hashable, Sendable {
    let budgetCents: Int
    let spentCents: Int
    let daysLeft: Int
    /// What the month should have used by the end of today if every covered day took the same share.
    let plannedToDateCents: Int
    /// What a covered day can take for the month to land on budget.
    let dailyPlanCents: Int

    init(budgetCents: Int, spentCents: Int, days: Int, todayIndex: Int, daysLeft: Int, firstDayIndex: Int) {
        let covered = max(1, max(1, days) - firstDayIndex)
        self.budgetCents = budgetCents
        self.spentCents = spentCents
        self.daysLeft = daysLeft
        plannedToDateCents = Int(BudgetPlan.roundHalfUp(Double(budgetCents * max(0, todayIndex + 1 - firstDayIndex)) / Double(covered)))
        dailyPlanCents = budgetCents / covered
    }

    var hasBudget: Bool { budgetCents > 0 }
    var leftCents: Int { budgetCents - spentCents }
    var isOver: Bool { hasBudget && leftCents < 0 }
    /// Positive when under plan, negative when over.
    var paceCents: Int { plannedToDateCents - spentCents }

    /// Per-day allowance from what is left, so the number only drops as money is spent.
    var dailyCents: Int {
        Self.daily(budgetCents: budgetCents, spentCents: spentCents, daysLeft: daysLeft)
    }

    static func daily(budgetCents: Int, spentCents: Int, daysLeft: Int) -> Int {
        let left = max(0, budgetCents - spentCents)
        return daysLeft > 0 ? left / daysLeft : left
    }
}
