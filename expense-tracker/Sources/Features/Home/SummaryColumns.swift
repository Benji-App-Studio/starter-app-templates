import SwiftUI

/// BALANCE | INCOME | EXPENSES split by dashed rules, each caption on its own highlighter stroke. At accessibility text sizes the three
/// figures stack into full-width rows so nothing truncates.
struct SummaryColumns: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    let totals: PeriodTotals

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: Theme.Spacing.sm) {
                row("Balance", totals.balance, Theme.highlightBalance)
                DashedRule()
                row("Income", totals.income, Theme.highlightIncome)
                DashedRule()
                row("Expenses", totals.expenses, Theme.highlightExpenses)
            }
        } else {
            HStack(spacing: 0) {
                column("Balance", totals.balance, Theme.highlightBalance)
                DashedRule(axis: .vertical).frame(height: 52)
                column("Income", totals.income, Theme.highlightIncome)
                DashedRule(axis: .vertical).frame(height: 52)
                column("Expenses", totals.expenses, Theme.highlightExpenses)
            }
        }
    }

    private func column(_ title: String, _ value: Double, _ highlight: Color) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            CaptionText(title, highlight: highlight)
            amount(value)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.xxs)
        .accessibilityElement(children: .combine)
    }

    private func row(_ title: String, _ value: Double, _ highlight: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            CaptionText(title, highlight: highlight)
            amount(value)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func amount(_ value: Double) -> some View {
        Text(model.money(value))
            .font(Theme.Typeface.summary)
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .contentTransition(.numericText(value: value))
    }
}
