import SwiftUI

/// Expenses grouped by day under ledger rules, amounts in one right-hand column. Each day opens
/// with its subtotal and a meter toward the daily plan. Rows open the edit sheet.
///
/// With `emptyToday` set (the Today tab), today is always printed first: when nothing is logged yet
/// its line is the add action, so an empty month still shows where the next entry goes.
struct ExpenseList: View {
    let expenses: [Expense]
    let now: Date
    let currency: String
    let title: String
    /// What a day can take for the month to land on budget; 0 hides the day meters.
    var dailyPlanCents = 0
    var emptyToday: EmptyToday?
    let onOpen: (Expense) -> Void

    var body: some View {
        let groups = DayGroup.make(from: expenses, now: now)
        let showsEmptyToday = emptyToday != nil && !groups.contains { Calendar.current.isDate($0.id, inSameDayAs: now) }

        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Theme.Spacing.md)
                Text(countText)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }

            LazyVStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                if showsEmptyToday, let emptyToday {
                    VStack(alignment: .leading, spacing: 0) {
                        DayGroupHeader(label: "Today", totalCents: 0, dailyPlanCents: dailyPlanCents, currency: currency)
                        Rule()
                        AddLine(title: emptyToday.title, detail: emptyToday.detail, speaksDetail: false, action: emptyToday.action)
                        Rule()
                    }
                }
                ForEach(groups) { group in
                    VStack(alignment: .leading, spacing: 0) {
                        DayGroupHeader(label: group.label, totalCents: group.totalCents, dailyPlanCents: dailyPlanCents, currency: currency)
                        Rule()
                        ForEach(group.expenses) { expense in
                            ExpenseRow(expense: expense, currency: currency) { onOpen(expense) }
                            Rule()
                        }
                    }
                }
            }
        }
    }

    private var countText: String {
        switch expenses.count {
        case 0: "Nothing logged yet"
        case 1: "1 expense"
        default: "\(expenses.count) expenses"
        }
    }
}
