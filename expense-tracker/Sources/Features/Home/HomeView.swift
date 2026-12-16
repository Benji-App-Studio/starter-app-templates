import SwiftData
import SwiftUI

/// The period at a glance: premium card, Summary (balance, income, expenses), the overall budget as
/// a tick bar, Income and Expenses by category, EDIT BUDGET, and the rose + to add a transaction.
struct HomeView: View {
    let openTutorial: () -> Void

    @Environment(AppModel.self) private var model
    @Query(sort: \Entry.date, order: .reverse) private var entries: [Entry]
    @Query(sort: \Category.order) private var categories: [Category]
    @State private var offset = 0
    @State private var sheet: EntrySheet?
    @State private var editsBudget = false
    @State private var showsSettings = false

    private var period: Period { model.period().shifted(by: offset, rules: model.rules) }

    var body: some View {
        let period = period
        let totals = PeriodTotals(entries: entries, period: period)
        let budget = BudgetMath(categories: categories, entries: entries, period: period, rules: model.rules,
                                auto: model.autoBudget, manual: model.manualBudget, carryOver: model.carryOver)
        let hasLimits = categories.contains { $0.kind == .expense && $0.limit != nil }

        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    if !model.entitled {
                        PremiumCard { model.presentsPaywall = true }
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        ScriptTitle("Summary")
                        SummaryColumns(totals: totals)
                        if model.showsOverallBar, budget.available > 0 {
                            OverallBudget(budget: budget)
                                .padding(.top, Theme.Spacing.xs)
                        }
                    }
                    if !model.budgetPromptAnswered, !hasLimits {
                        BudgetPromptCard(
                            no: { model.budgetPromptAnswered = true },
                            yes: { model.budgetPromptAnswered = true; editsBudget = true }
                        )
                    }
                    IncomeSection(categories: categories, totals: totals) { sheet = .new(.income) }
                    ExpensesSection(categories: categories, totals: totals) { sheet = .new(.expense) }
                    Button("Edit budget") { editsBudget = true }
                        .buttonStyle(.outline)
                        .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Size.fab + Theme.Spacing.xxl)
            }
            .scrollIndicators(.hidden)
            // The bar rides on the scroll view so content fades softly beneath it, never cut mid-glyph.
            .safeAreaBar(edge: .top) {
                HomeHeader(period: period, isCurrent: offset == 0, step: { offset += $0 }, reset: { offset = 0 }) {
                    showsSettings = true
                }
            }
        }
        .paperBackground()
        .overlay(alignment: .bottomTrailing) {
            AddButton { sheet = .new(.expense) }
                .padding(Theme.Spacing.gutter)
        }
        .animation(Motion.step, value: offset)
        .entryEditor($sheet)
        .sheet(isPresented: $editsBudget) { BudgetEditor() }
        .sheet(isPresented: $showsSettings) {
            SettingsView(openTutorial: {
                showsSettings = false
                openTutorial()
            })
        }
    }
}
