import SwiftUI

/// The app after the paywall: Counter, Milestones, History, Settings.
struct MainView: View {
    @State private var tab = AppTab.counter

    var body: some View {
        TabView(selection: $tab) {
            Tab("Counter", systemImage: "timer", value: AppTab.counter) {
                CounterView()
            }
            Tab("Milestones", systemImage: "flag", value: AppTab.milestones) {
                MilestonesView()
            }
            Tab("History", systemImage: "clock.arrow.circlepath", value: AppTab.history) {
                HistoryView()
            }
            Tab("Settings", systemImage: "gearshape", value: AppTab.settings) {
                SettingsView()
            }
        }
    }
}
