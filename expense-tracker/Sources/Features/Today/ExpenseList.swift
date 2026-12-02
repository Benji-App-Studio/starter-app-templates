import SwiftUI

/// Expenses grouped by day under ledger rules, amounts in one right-hand column. Rows open the
/// edit sheet.
struct ExpenseList: View {
    let expenses: [Expense]
    let now: Date
    let currency: String
    let title: String
    let onOpen: (Expense) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Theme.Spacing.md)
                Text(expenses.count == 1 ? "1 expense" : "\(expenses.count) expenses")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }

            LazyVStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                ForEach(DayGroup.make(from: expenses, now: now)) { group in
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Text(group.label)
                            Spacer(minLength: Theme.Spacing.md)
                            Text(Money.format(group.totalCents, currency: currency))
                                .monospacedDigit()
                        }
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .padding(.bottom, Theme.Spacing.xs)
                        .accessibilityElement(children: .combine)

                        Rule()
                        ForEach(group.expenses) { expense in
                            ExpenseRow(expense: expense, currency: currency) { onOpen(expense) }
                            Rule()
                        }
                    }
                }
            }
        }
    }
}
