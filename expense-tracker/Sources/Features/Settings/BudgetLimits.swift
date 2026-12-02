import SwiftUI

/// The monthly budget written out as the sum it is: each category limit on its own line, a double
/// rule, and the total in the serif. The line under it opens Budgets, where limits are changed.
struct BudgetLimits: View {
    let budgets: [CategoryBudget]
    let currency: String
    let openBudgets: () -> Void

    private var limited: [CategoryBudget] { budgets.filter { $0.limitCents > 0 } }
    private var totalCents: Int { limited.reduce(0) { $0 + $1.limitCents } }

    var body: some View {
        VStack(spacing: 0) {
            if limited.isEmpty {
                AddLine(title: "Set limits in Budgets", detail: "No limits yet", action: openBudgets)
                    .accessibilityHint("Opens Budgets")
                Rule()
            } else {
                VStack(spacing: 0) {
                    ForEach(limited) { budget in
                        BudgetLimitLine(category: SpendingCategory.byID(budget.categoryID), limitCents: budget.limitCents, currency: currency)
                    }
                }
                .padding(.vertical, Theme.Spacing.xs)
                Rule(double: true)
                // The label on its own line so the large figure never squeezes it on a small phone.
                VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                    Text("Monthly budget")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    MoneyText(cents: totalCents, currency: currency, font: Theme.Typeface.display)
                }
                .padding(.vertical, Theme.Spacing.sm)
                .accessibilityElement(children: .combine)
                Rule()
                AddLine(title: "Change limits in Budgets", symbol: "slider.horizontal.3", action: openBudgets)
                    .accessibilityHint("Opens Budgets")
                Rule()
            }
        }
    }
}
