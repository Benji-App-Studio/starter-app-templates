import SwiftUI

/// The app: Today, History, Settings. Logging opens as a sheet from Today, a past day or History.
struct MainView: View {
    @State private var tab = AppTab.today

    var body: some View {
        TabView(selection: $tab) {
            Tab("Today", systemImage: "fork.knife", value: .today) {
                TodayView()
            }
            Tab("History", systemImage: "chart.bar.xaxis", value: .history) {
                HistoryView()
            }
            Tab("Settings", systemImage: "gearshape", value: .settings) {
                SettingsView()
            }
        }
    }
}
