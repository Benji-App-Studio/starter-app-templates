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
    let onAdd: () -> Void
    let openBudgets: () -> Void

    @Query private var expenses: [Expense]
    @Query(sort: \CategoryBudget.position) private var budgets: [CategoryBudget]

    init(period: BudgetPeriod, now: Date, currency: String, startedAt: Date?, onOpen: @escaping (Expense) -> Void, onAdd: @escaping () -> Void, openBudgets: @escaping () -> Void) {
        self.period = period
        self.now = now
        self.currency = currency
        self.startedAt = startedAt
        self.onOpen = onOpen
        self.onAdd = onAdd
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
                    subtitle: daysLeft == 1 ? "Last day of the month" : "Day \(todayIndex + 1) of \(period.days)"
                )
                AllowanceHero(
                    allowance: allowance,
                    spentByDay: summary.spentByDay,
                    todayIndex: todayIndex,
                    edgeLabels: period.edgeLabels,
                    currency: currency,
                    openBudgets: openBudgets
                )
                if allowance.hasBudget {
                    DailySum(allowance: allowance, summary: summary, currency: currency)
                }
                ExpenseList(
                    expenses: expenses,
                    now: now,
                    currency: currency,
                    title: "Spending",
                    dailyPlanCents: allowance.hasBudget ? allowance.dailyPlanCents : 0,
                    emptyToday: EmptyToday(
                        title: expenses.isEmpty ? "Add your first expense" : "Add today's first expense",
                        detail: allowance.hasBudget && !allowance.isOver ? "\(Money.format(allowance.dailyCents, currency: currency)) to spend" : nil,
                        action: onAdd
                    ),
                    onOpen: onOpen
                )
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectStyle(.hard, for: .top)
    }
}
