import SwiftUI

/// The app after the paywall: four tabs and the raised log button in the middle of a custom bar.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab(value: AppTab.home) {
                HomeView().toolbarVisibility(.hidden, for: .tabBar)
            }
            Tab(value: AppTab.discover) {
                DiscoverView().toolbarVisibility(.hidden, for: .tabBar)
            }
            Tab(value: AppTab.records) {
                RecordsView().toolbarVisibility(.hidden, for: .tabBar)
            }
            Tab(value: AppTab.reports) {
                ReportsView().toolbarVisibility(.hidden, for: .tabBar)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            TabBar(selection: $model.tab) { model.startLog() }
        }
        .fullScreenCover(item: $model.logRequest) { request in
            LogFlowView(request: request)
        }
        .sensoryFeedback(.selection, trigger: model.tab)
        .sensoryFeedback(.impact(weight: .medium), trigger: model.logRequest?.id) { old, new in old == nil && new != nil }
    }
}
