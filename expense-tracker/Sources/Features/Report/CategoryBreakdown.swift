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
                VStack(alignment: .leading, spacing: 0) {
                    if !isCurrentMonth {
                        Text("Nothing was logged in \(summary.period.monthName).")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.bottom, Theme.Spacing.sm)
                    }
                    Rule()
                    if isCurrentMonth {
                        AddLine(title: "Add the first expense of \(summary.period.monthName)", action: onAdd)
                    } else {
                        AddLine(title: "Show this month", symbol: "arrow.uturn.forward", action: onShowCurrent)
                    }
                    Rule()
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
