import SwiftUI

/// The signed-in app: Today, Journal, Trends, Settings.
struct MainView: View {
    @State private var tab = AppTab.today

    var body: some View {
        TabView(selection: $tab) {
            Tab("Today", systemImage: "sun.max", value: .today) {
                TodayView(tab: $tab)
            }
            Tab("Journal", systemImage: "book.closed", value: .journal) {
                JournalView(tab: $tab)
            }
            Tab("Trends", systemImage: "chart.xyaxis.line", value: .trends) {
                TrendsView(tab: $tab)
            }
            Tab("Settings", systemImage: "gearshape", value: .settings) {
                SettingsView()
            }
        }
    }
}
