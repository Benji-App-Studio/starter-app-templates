import SwiftUI

/// One ledger line: the category symbol, what it was, and the amount in the right-hand column.
struct ExpenseRow: View {
    let expense: Expense
    let currency: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: expense.category.symbol)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .frame(width: Theme.Size.leadingColumn)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.hairline) {
                    Text(expense.title)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    Text(subtitle)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(Money.format(expense.amountCents, currency: currency))
                    .font(Theme.Typeface.money)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .layoutPriority(1)
            }
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(RowPressStyle())
        .accessibilityLabel("\(expense.title), \(Money.format(expense.amountCents, currency: currency))")
        .accessibilityHint("Opens the expense to edit")
    }

    /// The category when a note names the expense, otherwise the time it was logged.
    private var subtitle: String {
        expense.note.isEmpty ? expense.spentAt.formatted(date: .omitted, time: .shortened) : expense.category.label
    }
}
