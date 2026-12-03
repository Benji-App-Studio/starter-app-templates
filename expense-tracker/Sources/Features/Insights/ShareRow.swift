import SwiftUI

/// A category in Insights: disc, name and count, the share as a coloured badge, and the amount.
struct ShareRow: View {
    @Environment(AppModel.self) private var model
    let share: InsightShare
    let total: Double

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            CategoryDisc(symbol: share.symbol, colorIndex: share.colorIndex)
            VStack(alignment: .leading, spacing: 2) {
                Text(share.name)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(share.count == 1 ? "1 transaction" : "\(share.count) transactions")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            Text(total > 0 ? share.amount / total : 0, format: .percent.precision(.fractionLength(0)))
                .font(Theme.Typeface.caption.monospacedDigit())
                .foregroundStyle(Theme.color(share.colorIndex))
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, 3)
                .background(Theme.color(share.colorIndex).opacity(0.14), in: .capsule)
            Text(model.money(share.amount))
                .font(Theme.Typeface.callout.monospacedDigit())
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
        }
        .frame(minHeight: Theme.Size.row)
        .accessibilityElement(children: .combine)
    }
}
