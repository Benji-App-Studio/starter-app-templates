import SwiftUI

/// The app after the paywall: four tabs.
struct MainView: View {
    @State private var tab = AppTab.home

    var body: some View {
        TabView(selection: $tab) {
            Tab("Home", systemImage: "circle.circle", value: AppTab.home) {
                HomeView()
            }
            Tab("Explore", systemImage: "square.grid.2x2", value: AppTab.explore) {
                ExploreView()
            }
            Tab("Progress", systemImage: "chart.bar", value: AppTab.progress) {
                ProgressTab()
            }
            Tab("Profile", systemImage: "person.crop.circle", value: AppTab.profile) {
                ProfileView()
            }
        }
        .sensoryFeedback(.selection, trigger: tab)
    }
}
