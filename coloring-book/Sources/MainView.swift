import SwiftUI

/// The app after onboarding: Home, Library and My Work. The canvas and the paywall cover the tabs.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Home", systemImage: "house", value: AppTab.home) {
                HomeView()
            }
            Tab("Library", systemImage: "book", value: AppTab.library) {
                LibraryView()
            }
            Tab("My Work", systemImage: "person", value: AppTab.works) {
                MyWorkView()
            }
        }
        .sensoryFeedback(.selection, trigger: model.tab)
        .canvasCover($model.canvasRequest)
        .paywallCover($model.presentsPaywall)
    }
}
