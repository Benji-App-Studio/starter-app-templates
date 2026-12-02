import SwiftUI

/// The hero: the serif "left today" number over the month runway. Everything else on Today is
/// quieter than this.
struct AllowanceHero: View {
    let allowance: Allowance
    let spentByDay: [Int]
    let todayIndex: Int
    let edgeLabels: (start: String, end: String)
    let currency: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(allowance.hasBudget ? "Left today" : "Spent this month")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                MoneyText(
                    cents: allowance.hasBudget ? allowance.dailyCents : allowance.spentCents,
                    currency: currency,
                    font: Theme.Typeface.numeral,
                    color: allowance.isOver ? Theme.over : Theme.ink
                )
                .accessibilityAddTraits(.isHeader)
                Text(subline)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(allowance.isOver ? Theme.over : Theme.secondary)
                    .monospacedDigit()
                    .fixedSize(horizontal: false, vertical: true)
            }

            DayRunway(
                spentByDay: spentByDay,
                dailyPlanCents: allowance.hasBudget ? allowance.dailyPlanCents : 0,
                todayIndex: todayIndex,
                startLabel: edgeLabels.start,
                endLabel: edgeLabels.end
            )

            if allowance.hasBudget {
                HStack {
                    Text("Spent \(Money.format(allowance.spentCents, currency: currency))")
                    Spacer(minLength: Theme.Spacing.md)
                    Text("Daily plan \(Money.format(allowance.dailyPlanCents, currency: currency))")
                }
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }
        }
    }

    private var subline: String {
        let left = Money.format(abs(allowance.leftCents), currency: currency)
        if !allowance.hasBudget {
            return "Set a monthly budget to see a daily number."
        }
        if allowance.isOver {
            return "Over by \(left) this month"
        }
        if allowance.spentCents == 0 {
            return allowance.daysLeft == 1 ? "\(left) to spend today" : "\(left) to spend over \(allowance.daysLeft) days"
        }
        let pace = Money.format(abs(allowance.paceCents), currency: currency)
        let paceText = allowance.paceCents >= 0 ? "\(pace) under plan" : "\(pace) over plan"
        return "\(left) left this month, \(paceText)"
    }
}
