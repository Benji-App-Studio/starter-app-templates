import SwiftData
import SwiftUI

/// The app after the paywall: Today, Budgets, Report, Settings. Onboarding seeds the category limits
/// from the plan; this is the fallback for installs that reach the app without them.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @State private var tab = AppTab.today

    var body: some View {
        TabView(selection: $tab) {
            Tab("Today", systemImage: "book.closed", value: AppTab.today) {
                TodayView(openBudgets: openBudgets)
            }
            Tab("Budgets", systemImage: "chart.pie", value: AppTab.budgets) {
                BudgetsView()
            }
            Tab("Report", systemImage: "chart.bar", value: AppTab.report) {
                ReportView()
            }
            Tab("Settings", systemImage: "gearshape", value: AppTab.settings) {
                SettingsView(openBudgets: openBudgets)
            }
        }
        .onAppear { LedgerStore.seedBudgetsIfNeeded(context, plan: model.plan) }
    }

    private func openBudgets() {
        tab = .budgets
    }
}
