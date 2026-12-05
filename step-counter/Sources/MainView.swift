import SwiftData
import SwiftUI

/// The app after the paywall: four tabs, and the step cache kept fresh while the app is open.
struct MainView: View {
    @Environment(Profile.self) private var profile
    @Environment(ActivitySync.self) private var sync
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = AppTab.today

    var body: some View {
        TabView(selection: $tab) {
            Tab("Today", systemImage: "shoeprints.fill", value: AppTab.today) {
                TodayView()
            }
            Tab("Insights", systemImage: "chart.bar.xaxis", value: AppTab.insights) {
                InsightsView()
            }
            Tab("Workouts", systemImage: "figure.walk", value: AppTab.workouts) {
                WorkoutsView()
            }
            Tab("Awards", systemImage: "trophy", value: AppTab.awards) {
                AwardsView()
            }
        }
        .sensoryFeedback(.selection, trigger: tab)
        .task(id: scenePhase) {
            guard scenePhase == .active else {
                sync.stopLive()
                return
            }
            await sync.refresh(context: context, profile: profile)
            sync.startLive(context: context, profile: profile)
        }
    }
}
