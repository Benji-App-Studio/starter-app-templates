import SwiftUI

/// The hero: the serif "left today" number over the month runway. Everything else on Today is
/// quieter than this.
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

            DayRunway(
                spentByDay: spentByDay,
                dailyPlanCents: allowance.hasBudget ? allowance.dailyPlanCents : 0,
                todayIndex: todayIndex,
                startLabel: edgeLabels.start,
                endLabel: edgeLabels.end
            )

            if allowance.hasBudget {
                // One line when it fits, two at the largest text sizes.
                ViewThatFits(in: .horizontal) {
                    HStack {
                        Text(spentText)
                        Spacer(minLength: Theme.Spacing.md)
                        Text(planText)
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(spentText)
                        Text(planText)
                    }
                }
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .lineLimit(1)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var spentText: String {
        "Spent \(Money.format(allowance.spentCents, currency: currency))"
    }

    private var planText: String {
        "Daily plan \(Money.format(allowance.dailyPlanCents, currency: currency))"
    }

    private var subline: String {
        let left = Money.format(abs(allowance.leftCents), currency: currency)
        if !allowance.hasBudget {
            return "Give a category a limit and this becomes what you can spend each day."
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
