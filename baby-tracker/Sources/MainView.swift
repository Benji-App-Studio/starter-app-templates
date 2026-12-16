import SwiftUI

/// Five tabs, the same as the reference: Activity, History, Trends, Guides and Account.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Activity", systemImage: "asterisk", value: AppTab.activity) {
                ActivityView(openHistory: { model.tab = .history }).tint(Theme.accent)
            }
            Tab("History", systemImage: "calendar", value: AppTab.history) { HistoryView().tint(Theme.accent) }
            Tab("Trends", systemImage: "chart.line.uptrend.xyaxis", value: AppTab.trends) { TrendsView().tint(Theme.accent) }
            Tab("Guides", systemImage: "book.closed", value: AppTab.guides) { GuidesView().tint(Theme.accent) }
            Tab("Account", systemImage: "person.crop.circle", value: AppTab.account) { AccountView().tint(Theme.accent) }
        }
        // Selected tab in plum ink, the way the reference's flat bar reads; each tab's content keeps the teal accent.
        .tint(Theme.ink)
        .sensoryFeedback(.selection, trigger: model.tab)
    }
}
