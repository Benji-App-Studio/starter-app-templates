import SwiftUI

struct BreakdownRow: View {
    let category: SpendingCategory
    let cents: Int
    let totalCents: Int
    let currency: String

    private var share: Double { totalCents > 0 ? Double(cents) / Double(totalCents) : 0 }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.sm) {
                Circle()
                    .fill(Theme.tint(for: category))
                    .frame(width: Theme.Size.dot, height: Theme.Size.dot)
                    .frame(width: Theme.Size.leadingColumn)
                Text(category.label)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(share, format: .percent.precision(.fractionLength(0)))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
                Text(Money.format(cents, currency: currency))
                    .font(Theme.Typeface.money)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .layoutPriority(1)
            }
            RuleMeter(progress: share, color: Theme.tint(for: category))
                .padding(.leading, Theme.Size.leadingColumn + Theme.Spacing.sm)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
