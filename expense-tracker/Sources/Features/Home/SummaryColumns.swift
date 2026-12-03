import SwiftUI

/// BALANCE | INCOME | EXPENSES split by dashed rules. At accessibility text sizes the three
/// figures stack into full-width rows so nothing truncates.
struct SummaryColumns: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    let totals: PeriodTotals

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: Theme.Spacing.sm) {
                row("Balance", totals.balance)
                DashedRule()
                row("Income", totals.income)
                DashedRule()
                row("Expenses", totals.expenses)
            }
        } else {
            HStack(spacing: 0) {
                column("Balance", totals.balance)
                DashedRule(axis: .vertical).frame(height: 44)
                column("Income", totals.income)
                DashedRule(axis: .vertical).frame(height: 44)
                column("Expenses", totals.expenses)
            }
        }
    }

    private func column(_ title: String, _ value: Double) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            CaptionText(title, color: Theme.ink)
            amount(value)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.xxs)
        .accessibilityElement(children: .combine)
    }

    private func row(_ title: String, _ value: Double) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            CaptionText(title, color: Theme.ink)
            amount(value)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func amount(_ value: Double) -> some View {
        Text(model.money(value))
            .font(Theme.Typeface.amount)
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .contentTransition(.numericText(value: value))
    }
}
