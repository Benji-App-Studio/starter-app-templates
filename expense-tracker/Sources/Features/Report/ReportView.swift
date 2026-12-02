import SwiftData
import SwiftUI

/// The Report tab: six months against the budget, the selected month by category, and every
/// expense in it.
struct ReportView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: [SortDescriptor(\Expense.spentAt, order: .reverse)]) private var expenses: [Expense]
    @Query(sort: \CategoryBudget.position) private var budgets: [CategoryBudget]
    @State private var selectedIndex = Self.monthsShown - 1
    @State private var now = Date.now
    @State private var sheet: ExpenseSheetItem?

    static let monthsShown = 6

    var body: some View {
        let current = model.period(at: now)
        let history = (0..<Self.monthsShown).map { index in
            let period = current.shifted(by: index - Self.monthsShown + 1)
            let spent = expenses.reduce(0) { total, expense in period.contains(expense.spentAt) ? total + expense.amountCents : total }
            return PeriodTotal(period: period, spentCents: spent)
        }
        let selected = history[min(selectedIndex, history.count - 1)].period
        let summary = PeriodSummary(period: selected, records: expenses, limits: budgets.map(\.limit), startedAt: model.startedAt)

        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                ScreenHeader(title: "Report", subtitle: selected.label)

                if expenses.isEmpty {
                    EmptyReport(onAdd: add)
                } else {
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        PeriodChart(
                            history: history,
                            budgetCents: summary.budgetCents,
                            selectedIndex: $selectedIndex,
                            currency: model.currency
                        )
                        if summary.budgetCents > 0 {
                            BudgetDifference(summary: summary, currency: model.currency)
                        }
                    }

                    CategoryBreakdown(
                        summary: summary,
                        currency: model.currency,
                        isCurrentMonth: selectedIndex == Self.monthsShown - 1,
                        onAdd: add,
                        onShowCurrent: showCurrent
                    )

                    let monthExpenses = expenses.filter { selected.contains($0.spentAt) }
                    if !monthExpenses.isEmpty {
                        ExpenseList(expenses: monthExpenses, now: now, currency: model.currency, title: "Every expense", onOpen: open)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .background(Theme.paper)
        .expenseSheet($sheet, defaultCategoryID: model.plan.topCategoryID, currency: model.currency)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { now = .now }
        }
    }

    private func add() {
        sheet = ExpenseSheetItem()
    }

    private func open(_ expense: Expense) {
        sheet = ExpenseSheetItem(expense: expense)
    }

    private func showCurrent() {
        selectedIndex = Self.monthsShown - 1
    }
}
