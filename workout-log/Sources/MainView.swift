import SwiftUI

/// The app after the paywall: Home, Routines, History and Settings. The live workout covers all of
/// them as a full-screen cover, so the tab bar never shows during a session.
struct MainView: View {
    @Environment(Navigator.self) private var navigator

    var body: some View {
        @Bindable var navigator = navigator
        TabView(selection: $navigator.tab) {
            Tab("Home", systemImage: "circle.dashed", value: .home) {
                HomeView()
            }
            Tab("Routines", systemImage: "list.bullet.rectangle", value: .routines) {
                RoutinesView()
            }
            Tab("History", systemImage: "chart.bar.xaxis", value: .history) {
                HistoryView()
            }
            Tab("Settings", systemImage: "gearshape", value: .settings) {
                SettingsView()
            }
        }
        .fullScreenCover(isPresented: $navigator.showsWorkout) {
            WorkoutCover()
        }
    }
}
