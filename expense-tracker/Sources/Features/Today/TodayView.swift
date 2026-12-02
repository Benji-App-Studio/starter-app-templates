import SwiftUI

/// The Today tab: the "left today" number over the month runway, then the month's spending.
/// The add button is pinned above the tab bar so logging is one tap away; after a delete the Undo
/// line sits just above it.
struct TodayView: View {
    let openBudgets: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = Date.now
    @State private var sheet: ExpenseSheetItem?

    var body: some View {
        TodayLedger(
            period: model.period(at: now),
            now: now,
            currency: model.currency,
            startedAt: model.startedAt,
            onOpen: open,
            onAdd: add,
            openBudgets: openBudgets
        )
        .background(Theme.paper)
        .expenseSheet($sheet, defaultCategoryID: model.plan.topCategoryID, currency: model.currency, onSaved: refresh)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Add expense", action: add)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.paper)
        }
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

    private func refresh() {
        now = .now
    }
}
