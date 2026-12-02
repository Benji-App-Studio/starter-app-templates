import SwiftUI

/// "$240 under the $2,750 budget", in the over color when it is over.
struct BudgetDifference: View {
    let summary: PeriodSummary
    let currency: String

    var body: some View {
        let difference = summary.budgetCents - summary.spentCents
        let budget = Money.format(summary.budgetCents, currency: currency)
        let amount = Money.format(abs(difference), currency: currency)
        Text(difference < 0 ? "\(amount) over the \(budget) budget" : "\(amount) under the \(budget) budget")
            .font(Theme.Typeface.body)
            .foregroundStyle(difference < 0 ? Theme.over : Theme.secondary)
            .monospacedDigit()
    }
}
