import SwiftUI

/// The selected month by category: share, amount in the right-hand column, a thin meter in the
/// category's tint.
struct CategoryBreakdown: View {
    let summary: PeriodSummary
    let currency: String
    /// True when the selected month is the one running now, so the empty state can offer to log.
    let isCurrentMonth: Bool
    let onAdd: () -> Void
    let onShowCurrent: () -> Void

    var body: some View {
        let items = BreakdownItem.make(from: summary)

        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("By category")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)

            if items.isEmpty {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(isCurrentMonth ? "Nothing logged in \(summary.period.label) yet." : "Nothing was logged in \(summary.period.label).")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(action: isCurrentMonth ? onAdd : onShowCurrent) {
                        Text(isCurrentMonth ? "Add an expense" : "Show this month")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.accent)
                            .frame(minHeight: Theme.Size.hit)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                }
            } else {
                VStack(spacing: 0) {
                    Rule()
                    ForEach(items) { item in
                        BreakdownRow(category: item.category, cents: item.cents, totalCents: summary.spentCents, currency: currency)
                        Rule()
                    }
                }
            }
        }
    }
}
