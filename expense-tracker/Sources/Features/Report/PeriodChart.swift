import SwiftUI

/// Six months of spending as ruled bars against a dotted budget line, with the selected month's
/// total above them in the serif. Tap a month to open it below.
struct PeriodChart: View {
    let history: [PeriodTotal]
    let budgetCents: Int
    /// The selected month's categories, drawn as slices of its bar.
    let segments: [BarSegment]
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
                            segments: index == selectedIndex && !isOver(index) ? segments : [],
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
                .accessibilityElement(children: .contain)
                .accessibilityLabel(chartSummary)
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

    /// What VoiceOver says before the bars: the busiest month and how many went over the budget.
    private var chartSummary: String {
        var parts = ["Spending for the last \(history.count) months"]
        if let top = history.max(by: { $0.spentCents < $1.spentCents }), top.spentCents > 0 {
            parts.append("most in \(top.period.monthName), \(Money.format(top.spentCents, currency: currency))")
        }
        if budgetCents > 0 {
            let over = history.count { $0.spentCents > budgetCents }
            parts.append(over == 0 ? "no month over budget" : over == 1 ? "1 month over budget" : "\(over) months over budget")
        }
        return parts.joined(separator: ", ")
    }

    private func isOver(_ index: Int) -> Bool {
        budgetCents > 0 && history[index].spentCents > budgetCents
    }

    private func color(at index: Int) -> Color {
        if isOver(index) { return Theme.over }
        return index == selectedIndex ? Theme.accent : Theme.rule
    }
}
