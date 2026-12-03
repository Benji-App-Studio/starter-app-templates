import SwiftData
import SwiftUI

/// Home, Insights, Transactions, Accounts and Tutorial. Seeds the starter categories and catches
/// repeating transactions up to today whenever the app comes forward.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = AppTab.home

    var body: some View {
        TabView(selection: $tab) {
            Tab("Home", systemImage: "camera.macro", value: AppTab.home) {
                HomeView(openTutorial: { tab = .tutorial })
            }
            Tab("Insights", systemImage: "chart.pie", value: AppTab.insights) {
                InsightsView()
            }
            Tab("Transactions", systemImage: "list.bullet.rectangle", value: AppTab.transactions) {
                TransactionsView()
            }
            Tab("Accounts", systemImage: "building.columns", value: AppTab.accounts) {
                AccountsView()
            }
            Tab("Tutorial", systemImage: "graduationcap", value: AppTab.tutorial) {
                TutorialView()
            }
        }
        .sensoryFeedback(.selection, trigger: tab) { _, _ in model.haptics }
        .onAppear(perform: refresh)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refresh() }
        }
    }

    private func refresh() {
        LedgerStore.seedIfNeeded(context)
        if !model.goalAccountSeeded {
            LedgerStore.seedGoalAccount(context, picks: model.answers["saveFor"] ?? [])
            model.goalAccountSeeded = true
        }
        LedgerStore.catchUpRepeats(context, paidByDefault: model.paidByDefault)
    }
}
