import SwiftUI

/// The selected month by category: share, amount in the right-hand column, a thin meter in the
/// category's tint.
struct CategoryBreakdown: View {
    let summary: PeriodSummary
    let currency: String

    var body: some View {
        let items = BreakdownItem.make(from: summary)

        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("By category")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)

            if items.isEmpty {
                Text("Nothing was logged in \(summary.period.label).")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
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
