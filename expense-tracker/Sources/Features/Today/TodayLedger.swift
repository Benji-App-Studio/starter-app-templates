import SwiftData
import SwiftUI

/// The Today page for one budget month. Its query is built for that month, so it is rebuilt when
/// the month or the reset day changes.
struct TodayLedger: View {
    let period: BudgetPeriod
    let now: Date
    let currency: String
    let startedAt: Date?
    let onOpen: (Expense) -> Void
    let openBudgets: () -> Void

    @Query private var expenses: [Expense]
    @Query(sort: \CategoryBudget.position) private var budgets: [CategoryBudget]

    init(period: BudgetPeriod, now: Date, currency: String, startedAt: Date?, onOpen: @escaping (Expense) -> Void, openBudgets: @escaping () -> Void) {
        self.period = period
        self.now = now
        self.currency = currency
        self.startedAt = startedAt
        self.onOpen = onOpen
        self.openBudgets = openBudgets
        let start = period.start
        let end = period.end
        _expenses = Query(
            filter: #Predicate<Expense> { $0.spentAt >= start && $0.spentAt < end },
            sort: [SortDescriptor(\Expense.spentAt, order: .reverse)]
        )
    }

    var body: some View {
        let summary = PeriodSummary(period: period, records: expenses, limits: budgets.map(\.limit), startedAt: startedAt)
        let daysLeft = period.daysLeft(at: now)
        let todayIndex = period.dayIndex(of: now)
        let allowance = Allowance(
            budgetCents: summary.budgetCents,
            spentCents: summary.spentCents,
            days: period.days,
            todayIndex: todayIndex,
            daysLeft: daysLeft,
            firstDayIndex: summary.firstDayIndex
        )

        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                ScreenHeader(
                    title: period.label,
                    subtitle: daysLeft == 1 ? "Last day of the month" : "\(daysLeft) days left"
                )
                AllowanceHero(
                    allowance: allowance,
                    spentByDay: summary.spentByDay,
                    todayIndex: todayIndex,
                    edgeLabels: period.edgeLabels,
                    currency: currency,
                    openBudgets: openBudgets
                )
                if expenses.isEmpty {
                    EmptyLedger()
                } else {
                    ExpenseList(expenses: expenses, now: now, currency: currency, title: "Spending", onOpen: onOpen)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
    }
}
