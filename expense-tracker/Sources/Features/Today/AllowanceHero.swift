import SwiftUI

/// The hero: the serif "left today" number over the month runway and its legend. Everything else
/// on Today is quieter than this.
struct AllowanceHero: View {
    let allowance: Allowance
    let spentByDay: [Int]
    let todayIndex: Int
    let edgeLabels: (start: String, end: String)
    let currency: String
    let openBudgets: () -> Void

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
                Text(subline)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(allowance.isOver ? Theme.over : Theme.secondary)
                    .monospacedDigit()
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Label, number and subline read as one sentence.
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            if !allowance.hasBudget {
                Button(action: openBudgets) {
                    Text("Set limits in Budgets")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.hit)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                DayRunway(
                    spentByDay: spentByDay,
                    dailyPlanCents: allowance.hasBudget ? allowance.dailyPlanCents : 0,
                    todayIndex: todayIndex,
                    startLabel: edgeLabels.start,
                    endLabel: edgeLabels.end
                )
                if allowance.hasBudget {
                    RunwayLegend(dailyPlanCents: allowance.dailyPlanCents, currency: currency)
                }
            }
        }
    }

    /// The pace against plan. The amounts themselves are printed in the sum under the runway, so
    /// this line only says how the month is going.
    private var subline: String {
        if !allowance.hasBudget {
            return "Give a category a limit and this becomes what you can spend each day."
        }
        if allowance.isOver {
            return "The month is over budget"
        }
        if allowance.spentCents == 0 {
            return "Nothing spent yet this month"
        }
        let pace = Money.format(abs(allowance.paceCents), currency: currency)
        return allowance.paceCents >= 0 ? "\(pace) under plan so far" : "\(pace) over plan so far"
    }
}
