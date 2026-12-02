import SwiftUI

/// The app after the paywall: Today, Progress and Settings.
struct MainView: View {
    @State private var tab = AppTab.today

    var body: some View {
        TabView(selection: $tab) {
            Tab("Today", systemImage: "checklist", value: .today) {
                TodayView()
            }
            Tab("Progress", systemImage: "square.grid.3x3.fill", value: .progress) {
                ProgressScreen()
            }
            Tab("Settings", systemImage: "gearshape", value: .settings) {
                SettingsView()
            }
        }
    }
}
