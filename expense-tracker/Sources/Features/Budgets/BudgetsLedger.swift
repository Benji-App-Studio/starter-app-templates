import SwiftData
import SwiftUI

/// The Budgets page for one budget month.
struct BudgetsLedger: View {
    let period: BudgetPeriod
    let now: Date
    let currency: String
    let startedAt: Date?

    @Query private var expenses: [Expense]
    @Query(sort: \CategoryBudget.position) private var budgets: [CategoryBudget]
    @State private var editing: LimitEditorItem?
    @State private var savedCount = 0

    init(period: BudgetPeriod, now: Date, currency: String, startedAt: Date?) {
        self.period = period
        self.now = now
        self.currency = currency
        self.startedAt = startedAt
        let start = period.start
        let end = period.end
        _expenses = Query(filter: #Predicate<Expense> { $0.spentAt >= start && $0.spentAt < end })
    }

    var body: some View {
        let summary = PeriodSummary(period: period, records: expenses, limits: budgets.map(\.limit), startedAt: startedAt)
        let isOver = summary.budgetCents > 0 && summary.spentCents > summary.budgetCents
        let pace = summary.plannedShare(at: now)

        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                ScreenHeader(title: "Budgets", subtitle: subtitle(summary))

                VStack(spacing: Theme.Spacing.md) {
                    CategoryRing(summary: summary, paceShare: pace)
                        .frame(width: Theme.Size.ring, height: Theme.Size.ring)
                        .overlay {
                            RingCenter(spentCents: summary.spentCents, budgetCents: summary.budgetCents, isOver: isOver, currency: currency)
                                .padding(Theme.Stroke.ring * 2.5)
                        }
                    Text(summary.budgetCents > 0
                        ? "Each arc is a category's limit. The ink tick on it is where spending should be by today."
                        : "No limits yet. Tap a category below to give it one.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 0) {
                    Rule()
                    ForEach(SpendingCategory.all) { category in
                        BudgetRow(
                            category: category,
                            spentCents: summary.spentByCategory[category.id] ?? 0,
                            limitCents: summary.limits[category.id] ?? 0,
                            paceShare: pace,
                            currency: currency
                        ) {
                            edit(category, summary: summary)
                        }
                        Rule()
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .sheet(item: $editing) { item in
            LimitEditorSheet(item: item, onSaved: limitSaved)
        }
        .sensoryFeedback(.success, trigger: savedCount)
    }

    private func subtitle(_ summary: PeriodSummary) -> String {
        let amount = Money.format(summary.budgetCents, currency: currency)
        return "\(period.label), \(amount) \(summary.firstDayIndex > 0 ? "this month" : "a month")"
    }

    private func limitSaved() {
        savedCount += 1
    }

    private func edit(_ category: SpendingCategory, summary: PeriodSummary) {
        editing = LimitEditorItem(
            category: category,
            monthlyLimitCents: summary.monthlyLimits[category.id] ?? 0,
            spentCents: summary.spentByCategory[category.id] ?? 0
        )
    }
}
