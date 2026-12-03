import SwiftUI

/// "Expenses" in script with SPENT on the right: every budgeted category plus any other with spending.
struct ExpensesSection: View {
    let categories: [Category]
    let totals: PeriodTotals
    let add: () -> Void

    var body: some View {
        let rows = categories
            .filter { $0.kind == .expense && ($0.limit != nil || (totals.spentByCategory[$0.id] ?? 0) > 0) }
            .sorted { lhs, rhs in
                if (lhs.limit != nil) != (rhs.limit != nil) { return lhs.limit != nil }
                return (totals.spentByCategory[lhs.id] ?? 0) > (totals.spentByCategory[rhs.id] ?? 0)
            }
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .center) {
                ScriptTitle("Expenses")
                Spacer()
                CaptionText("Spent")
            }
            if rows.isEmpty {
                EmptyLineCard(text: "You don't have any expenses for this time period. Tap to add one.",
                              color: Theme.accent, action: add)
            } else {
                ForEach(rows) { category in
                    CategoryLine(category: category, amount: totals.spentByCategory[category.id] ?? 0)
                }
            }
        }
    }
}
