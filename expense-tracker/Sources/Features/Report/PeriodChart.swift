import SwiftUI

/// Six months of spending as ruled bars against a dotted budget line, with the selected month's
/// total above them in the serif. Tap a month to open it below.
struct PeriodChart: View {
    let history: [PeriodTotal]
    let budgetCents: Int
    @Binding var selectedIndex: Int
    let currency: String

    private var height: CGFloat { Theme.Size.chart }
    private var maxCents: Double {
        Double(max(budgetCents, history.map(\.spentCents).max() ?? 0, 1)) * 1.08
    }

    var body: some View {
        let selected = history[min(selectedIndex, history.count - 1)]

        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Spent in \(selected.period.monthName)")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                MoneyText(cents: selected.spentCents, currency: currency, font: Theme.Typeface.display)
            }

            VStack(spacing: Theme.Spacing.xs) {
                HStack(alignment: .bottom, spacing: Theme.Spacing.sm) {
                    ForEach(history.indices, id: \.self) { index in
                        PeriodBar(
                            total: history[index],
                            share: Double(history[index].spentCents) / maxCents,
                            color: color(at: index),
                            isSelected: index == selectedIndex,
                            height: height,
                            currency: currency
                        ) {
                            selectedIndex = index
                        }
                    }
                }
                .overlay(alignment: .top) {
                    if budgetCents > 0 {
                        DottedLine()
                            .stroke(Theme.secondary, style: Theme.Stroke.dotted)
                            .frame(height: Theme.Spacing.hairline)
                            .offset(y: height - height * Double(budgetCents) / maxCents - 1)
                            .allowsHitTesting(false)
                    }
                }
            }

            if budgetCents > 0 {
                HStack(spacing: Theme.Spacing.xs) {
                    DottedLine()
                        .stroke(Theme.secondary, style: Theme.Stroke.dotted)
                        .frame(width: Theme.Spacing.xl, height: Theme.Spacing.hairline)
                    Text("\(selected.period.monthName) budget, \(Money.format(budgetCents, currency: currency))")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                        .lineLimit(1)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .sensoryFeedback(.selection, trigger: selectedIndex)
    }

    private func color(at index: Int) -> Color {
        if budgetCents > 0 && history[index].spentCents > budgetCents { return Theme.over }
        return index == selectedIndex ? Theme.accent : Theme.rule
    }
}
