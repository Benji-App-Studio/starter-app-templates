import SwiftUI

/// The subtotal line over one day's expenses: the day, what it cost, and a meter toward the daily
/// plan that turns the over color past it ("$29 over" says it in words too).
struct DayGroupHeader: View {
    let label: String
    let totalCents: Int
    /// 0 when there is no budget; the meter is left out then.
    let dailyPlanCents: Int
    let currency: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var hasPlan: Bool { dailyPlanCents > 0 }
    private var overCents: Int { hasPlan ? totalCents - dailyPlanCents : 0 }
    private var isOver: Bool { overCents > 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Group {
                // At accessibility sizes the total goes under the day instead of squeezing it.
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        dayText
                        totalLine
                    }
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.md) {
                        dayText
                            .lineLimit(1)
                        Spacer(minLength: 0)
                        totalLine
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                }
            }
            .font(Theme.Typeface.caption)

            if hasPlan {
                RuleMeter(progress: Double(totalCents) / Double(dailyPlanCents), color: isOver ? Theme.over : Theme.accent)
            }
        }
        .padding(.bottom, Theme.Spacing.xs)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(accessibilityValue)
    }

    private var dayText: some View {
        Text(label)
            .foregroundStyle(Theme.ink)
    }

    private var totalLine: some View {
        Text(totalText)
            .foregroundStyle(isOver ? Theme.over : Theme.secondary)
            .monospacedDigit()
    }

    private var totalText: String {
        let total = Money.format(totalCents, currency: currency)
        guard hasPlan else { return total }
        if isOver { return "\(total), \(Money.format(overCents, currency: currency)) over" }
        return "\(total) of \(Money.format(dailyPlanCents, currency: currency))"
    }

    /// The daily plan is read once, by the runway key; each day only says where it landed.
    private var accessibilityValue: String {
        let total = Money.format(totalCents, currency: currency)
        guard hasPlan else { return "\(total) spent" }
        if isOver { return "\(total) spent, \(Money.format(overCents, currency: currency)) over the daily plan" }
        return "\(total) spent, within the daily plan"
    }
}
