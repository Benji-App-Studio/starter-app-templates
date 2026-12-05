import SwiftUI

/// The app: Home, Library, Settings, and the Pro sheet any screen can raise.
struct MainView: View {
    @Environment(Router.self) private var router
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.tab) {
            Tab("Home", systemImage: "house", value: AppTab.home) {
                HomeView()
            }
            Tab("Library", systemImage: "books.vertical", value: AppTab.library) {
                LibraryView()
            }
            Tab("Settings", systemImage: "gearshape", value: AppTab.settings) {
                SettingsView()
            }
        }
        .sheet(isPresented: $router.showsPaywall) {
            PaywallView { router.showsPaywall = false }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { router.showsPaywall = false }
        }
        .haptic(.selection, trigger: router.tab)
    }
}
