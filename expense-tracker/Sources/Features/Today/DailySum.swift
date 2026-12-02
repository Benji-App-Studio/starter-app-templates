import SwiftUI

/// How the daily number is made, written out as a ledger sum under the runway:
///
///     Budget for November ............ $2,750
///     Spent so far ................. − $1,184
///     Left this month ................ $1,566
///     Days left, today included .......... ÷ 12
///     ═════════════════════════════════════════
///     Left today ....................... $130
///
/// Every figure counts to its new value when an expense lands. The last line repeats the hero, so
/// VoiceOver skips it.
struct DailySum: View {
    let allowance: Allowance
    let summary: PeriodSummary
    let currency: String

    var body: some View {
        VStack(spacing: 0) {
            line(budgetLabel) {
                MoneyText(cents: allowance.budgetCents, currency: currency)
            }
            Rule()
            line("Spent so far") {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                    Text(verbatim: "−")
                        .font(Theme.Typeface.money)
                        .foregroundStyle(Theme.secondary)
                        .accessibilityHidden(true)
                    MoneyText(cents: allowance.spentCents, currency: currency)
                }
            }
            Rule()
            line(allowance.isOver ? "Over budget this month" : "Left this month", labelStyle: allowance.isOver ? Theme.over : Theme.secondary) {
                MoneyText(cents: abs(allowance.leftCents), currency: currency, color: allowance.isOver ? Theme.over : Theme.ink)
            }
            if !allowance.isOver {
                Rule()
                line("Days left, today included") {
                    Text(verbatim: "÷ \(allowance.daysLeft)")
                        .font(Theme.Typeface.money)
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                        .lineLimit(1)
                        .accessibilityLabel("\(allowance.daysLeft)")
                }
            }
            Rule(double: true)
            line("Left today", labelStyle: Theme.ink) {
                MoneyText(cents: allowance.dailyCents, currency: currency, color: allowance.isOver ? Theme.over : Theme.accent)
            }
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .contain)
    }

    private func line<Value: View>(_ label: String, labelStyle: Color = Theme.secondary, @ViewBuilder value: () -> Value) -> some View {
        LeaderRow(label: label, labelStyle: labelStyle, value: value)
            .padding(.vertical, Theme.Spacing.sm)
    }

    /// "Budget for November", or "Budget from 27 Nov" in the month the person started in, where the
    /// budget only covers the days from then on.
    private var budgetLabel: String {
        guard summary.firstDayIndex > 0,
              let first = Calendar.current.date(byAdding: .day, value: summary.firstDayIndex, to: summary.period.start)
        else { return summary.period.startDay == 1 ? "Budget for \(summary.period.monthName)" : "Budget this month" }
        return "Budget from \(first.formatted(.dateTime.day().month(.abbreviated)))"
    }
}
