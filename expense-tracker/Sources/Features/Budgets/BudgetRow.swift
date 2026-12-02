import SwiftUI

/// One category on the Budgets page: its tint dot, what it has spent of its limit, what is left in
/// the right-hand column, and a meter rule under it.
struct BudgetRow: View {
    let category: SpendingCategory
    let spentCents: Int
    let limitCents: Int
    /// Share of the month that should be spent by today; places the tick on the meter.
    let paceShare: Double
    let currency: String
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var hasLimit: Bool { limitCents > 0 }
    private var isOver: Bool { hasLimit && spentCents > limitCents }

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.sm) {
                HStack(spacing: Theme.Spacing.sm) {
                    Circle()
                        .fill(Theme.tint(for: category))
                        .frame(width: Theme.Size.dot, height: Theme.Size.dot)
                        .frame(width: Theme.Size.leadingColumn)
                    VStack(alignment: .leading, spacing: Theme.Spacing.hairline) {
                        Text(category.label)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .monospacedDigit()
                            .lineLimit(1)
                        // At accessibility sizes what is left goes under the label instead of squeezing it.
                        if dynamicTypeSize.isAccessibilitySize {
                            statusText
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if !dynamicTypeSize.isAccessibilitySize {
                        statusText
                            .layoutPriority(1)
                    }
                }
                RuleMeter(
                    progress: hasLimit ? Double(spentCents) / Double(limitCents) : 0,
                    color: isOver ? Theme.over : Theme.tint(for: category),
                    mark: hasLimit ? paceShare : nil
                )
                    .padding(.leading, Theme.Size.leadingColumn + Theme.Spacing.sm)
            }
            .padding(.vertical, Theme.Spacing.md)
            .contentShape(.rect)
        }
        .buttonStyle(RowPressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(category.label), \(status)")
        .accessibilityValue(hasLimit ? "\(detail), \(Money.format(plannedCents, currency: currency)) planned by today" : detail)
        .accessibilityHint("Opens the monthly limit")
        .accessibilityAddTraits(.isButton)
    }

    private var statusText: some View {
        Text(status)
            .font(hasLimit ? Theme.Typeface.money : Theme.Typeface.callout)
            .foregroundStyle(isOver ? Theme.over : hasLimit ? Theme.ink : Theme.accent)
            .monospacedDigit()
            .lineLimit(1)
    }

    private var plannedCents: Int {
        Int(BudgetPlan.roundHalfUp(Double(limitCents) * paceShare))
    }

    private var detail: String {
        hasLimit
            ? "\(Money.format(spentCents, currency: currency)) of \(Money.format(limitCents, currency: currency))"
            : "\(Money.format(spentCents, currency: currency)) spent"
    }

    private var status: String {
        if !hasLimit { return "Set a limit" }
        if isOver { return "\(Money.format(spentCents - limitCents, currency: currency)) over" }
        return "\(Money.format(limitCents - spentCents, currency: currency)) left"
    }
}
