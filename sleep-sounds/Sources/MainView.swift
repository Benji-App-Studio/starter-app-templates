import SwiftUI

/// The app after the paywall and the tour: Home, Sounds, Sleep in the centre, Insights, Library,
/// with the mini player above the tab bar on every tab.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(Mixer.self) private var mixer
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Home", systemImage: "house", value: AppTab.home) {
                HomeView()
            }
            Tab("Sounds", systemImage: "square.grid.2x2", value: AppTab.sounds) {
                SoundsView()
            }
            Tab("Sleep", systemImage: "moon.fill", value: AppTab.sleep) {
                SleepView()
            }
            Tab("Insights", systemImage: "chart.bar", value: AppTab.insights) {
                InsightsView()
            }
            Tab("Library", systemImage: "heart.text.square", value: AppTab.library) {
                LibraryView()
            }
        }
        .sensoryFeedback(.selection, trigger: model.tab)
        .tabViewBottomAccessory {
            MiniPlayer()
        }
        .sheet(isPresented: $model.presentsMixer) {
            MixerSheet()
        }
        .sheet(isPresented: $model.presentsProfile) {
            SettingsView()
        }
        .fullScreenCover(isPresented: $model.presentsPaywall) {
            PaywallView { model.presentsPaywall = false }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.presentsPaywall = false }
        }
        // A hold that ran past its timer or 30 minutes ends, so no screen says "paused" about it.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { mixer.endLapsedHold() }
        }
        .task {
            let plan = NightPlanner.plan(for: model.answers)
            mixer.seed(sounds: plan.sounds, timerMinutes: plan.timerMinutes)
        }
    }
}
