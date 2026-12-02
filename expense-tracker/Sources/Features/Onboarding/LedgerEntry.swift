import Foundation

/// How an onboarding answer reads once it is written into the ledger.
enum LedgerEntry {
    /// The money, category or day an answer stands for, e.g. "$2,750" for the $2,000 to $3,500 band.
    static func value(for question: OnboardingQuestion, answers: [String: String], currency: String) -> String {
        let plan = BudgetPlan(answers: answers)
        switch question.id {
        case "budget":
            return Money.format(plan.monthlyCents, currency: currency)
        case "topCategory":
            return SpendingCategory.byID(plan.topCategoryID).label
        case "payday":
            return "The \(BudgetPeriod.ordinal(plan.startDay))"
        default:
            let answer = answers[question.id]
            return question.options.first { $0.id == answer }?.label ?? ""
        }
    }

    /// The daily number on day one of the plan: the monthly budget over the days of the month.
    static func dailyCents(answers: [String: String], now: Date = .now) -> Int {
        let plan = BudgetPlan(answers: answers)
        let days = BudgetPeriod.containing(now, startDay: plan.startDay).days
        return Allowance.daily(budgetCents: plan.monthlyCents, spentCents: 0, daysLeft: days)
    }
}
