import SwiftUI

/// The app after the paywall: Mix, Saved, Nights, Settings.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Mix", systemImage: "moon.stars", value: AppTab.mix) {
                MixView()
            }
            Tab("Saved", systemImage: "bookmark", value: AppTab.saved) {
                SavedView()
            }
            Tab("Nights", systemImage: "chart.bar", value: AppTab.nights) {
                NightsView()
            }
            Tab("Settings", systemImage: "gearshape", value: AppTab.settings) {
                SettingsView()
            }
        }
    }
}
