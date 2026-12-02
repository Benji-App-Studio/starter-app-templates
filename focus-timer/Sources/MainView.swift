import SwiftUI

/// The subscribed app: Focus, History, Settings. Focus hides the tab bar while a session runs.
struct MainView: View {
    @State private var tab = MainTab.focus

    var body: some View {
        TabView(selection: $tab) {
            Tab("Focus", systemImage: "timer", value: .focus) {
                // A stack only so the tab bar can be hidden during a session; Focus has no bar of its own.
                NavigationStack {
                    FocusView()
                        .toolbarVisibility(.hidden, for: .navigationBar)
                }
            }
            Tab("History", systemImage: "clock.arrow.circlepath", value: .history) {
                HistoryView(onSetDial: showFocus)
            }
            Tab("Settings", systemImage: "gearshape", value: .settings) {
                SettingsView()
            }
        }
    }

    private func showFocus() {
        tab = .focus
    }
}
