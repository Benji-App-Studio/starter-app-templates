import SwiftUI

/// The Today tab: the "left today" number over the month runway, then the month's spending.
/// The add button is pinned above the tab bar so logging is one tap away.
struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = Date.now
    @State private var sheet: ExpenseSheetItem?
    @State private var savedCount = 0

    var body: some View {
        TodayLedger(
            period: model.period(at: now),
            now: now,
            currency: model.currency,
            startedAt: model.startedAt,
            onOpen: open
        )
        .background(Theme.paper)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Add expense") { sheet = ExpenseSheetItem() }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.paper)
        }
        .sheet(item: $sheet) { item in
            ExpenseSheet(item: item, defaultCategoryID: model.plan.topCategoryID, onSaved: logged)
        }
        .sensoryFeedback(.success, trigger: savedCount)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { now = .now }
        }
    }

    private func open(_ expense: Expense) {
        sheet = ExpenseSheetItem(expense: expense)
    }

    private func logged() {
        now = .now
        savedCount += 1
    }
}
