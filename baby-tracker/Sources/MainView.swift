import SwiftUI

/// Five tabs, the same as the reference: Activity, History, Trends, Guides and Account.
struct MainView: View {
    @State private var tab: AppTab = .activity

    var body: some View {
        TabView(selection: $tab) {
            Tab("Activity", systemImage: "square.grid.2x2", value: AppTab.activity) { ActivityView() }
            Tab("History", systemImage: "calendar", value: AppTab.history) { HistoryView() }
            Tab("Trends", systemImage: "chart.bar", value: AppTab.trends) { TrendsView() }
            Tab("Guides", systemImage: "book", value: AppTab.guides) { GuidesView() }
            Tab("Account", systemImage: "person.crop.circle", value: AppTab.account) { AccountView() }
        }
        .sensoryFeedback(.selection, trigger: tab)
    }
}
