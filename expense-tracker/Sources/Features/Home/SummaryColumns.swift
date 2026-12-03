import SwiftUI

/// BALANCE | INCOME | EXPENSES split by dashed rules.
struct SummaryColumns: View {
    @Environment(AppModel.self) private var model
    let totals: PeriodTotals

    var body: some View {
        HStack(spacing: 0) {
            column("Balance", totals.balance)
            DashedRule(axis: .vertical).frame(height: 44)
            column("Income", totals.income)
            DashedRule(axis: .vertical).frame(height: 44)
            column("Expenses", totals.expenses)
        }
    }

    private func column(_ title: String, _ value: Double) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            CaptionText(title, color: Theme.ink)
            Text(model.money(value))
                .font(Theme.Typeface.amount)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .contentTransition(.numericText(value: value))
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.xxs)
        .accessibilityElement(children: .combine)
    }
}
