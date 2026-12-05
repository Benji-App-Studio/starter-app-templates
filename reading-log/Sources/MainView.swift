import SwiftUI

/// The app: five tabs in the reference's order. Where the reference has an AI assistant, this app
/// has Quill's page, built from the reader's own numbers. A paywall opened from inside the app
/// comes up as a sheet.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("My Books", systemImage: "books.vertical", value: AppTab.books) { Text("Books") }
            Tab("Goals", systemImage: "target", value: AppTab.goals) { Text("Goals") }
            Tab("Stats", systemImage: "chart.bar", value: AppTab.stats) { Text("Stats") }
            Tab(AppConfig.mascotName, systemImage: "sparkles", value: AppTab.quill) { Text("Quill") }
            Tab("Store", systemImage: "leaf", value: AppTab.store) { Text("Store") }
        }
        .sensoryFeedback(.selection, trigger: model.tab)
        .sheet(item: $model.presentedPaywall) { entry in
            switch entry {
            case .plans: PlansView { model.presentedPaywall = nil }
            case .offer: OfferView { model.presentedPaywall = nil }
            }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.presentedPaywall = nil }
        }
    }
}
