import SwiftUI

/// One category limit in the Settings budget sum: its tint dot, then "Groceries ...... $360".
struct BudgetLimitLine: View {
    let category: SpendingCategory
    let limitCents: Int
    let currency: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Circle()
                .fill(Theme.tint(for: category))
                .frame(width: Theme.Size.dot, height: Theme.Size.dot)
                .frame(width: Theme.Size.leadingColumn)
                .accessibilityHidden(true)
            LeaderRow(label: category.label) {
                Text(Money.format(limitCents, currency: currency))
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}
