import SwiftUI

/// "Income" in script with each income category earned this period, or the dashed empty card.
struct IncomeSection: View {
    let categories: [Category]
    let totals: PeriodTotals
    let add: () -> Void

    var body: some View {
        let rows = categories
            .filter { $0.kind == .income && (totals.earnedByCategory[$0.id] ?? 0) > 0 }
            .sorted { (totals.earnedByCategory[$0.id] ?? 0) > (totals.earnedByCategory[$1.id] ?? 0) }
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ScriptTitle("Income")
            if rows.isEmpty {
                EmptyLineCard(text: "You don't have any income for this time period. Tap to add one.", action: add)
            } else {
                ForEach(rows) { category in
                    CategoryLine(category: category, amount: totals.earnedByCategory[category.id] ?? 0)
                }
            }
        }
    }
}
