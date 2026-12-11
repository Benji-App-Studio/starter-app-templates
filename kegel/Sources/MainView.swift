import SwiftUI

/// The app after the paywall: today's plan, articles, progress and settings.
struct MainView: View {
    @State private var tab: AppTab = .plan

    var body: some View {
        TabView(selection: $tab) {
            Tab("Plan", systemImage: "list.bullet.clipboard", value: .plan) {
                PlanTab()
            }
            Tab("Learn", systemImage: "book", value: .learn) {
                LearnTab()
            }
            Tab("Progress", systemImage: "chart.bar.xaxis", value: .progress) {
                ProgressTab(selectedTab: $tab)
            }
            Tab("Settings", systemImage: "gearshape", value: .settings) {
                SettingsView()
            }
        }
        .sensoryFeedback(.selection, trigger: tab)
    }
}
