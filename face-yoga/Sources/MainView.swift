import SwiftUI

/// The app: four tabs as in the reference (Exercise, Today, Statistics, Me). The paywall opened
/// from inside the app comes up as a sheet.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Exercise", systemImage: "figure.mind.and.body", value: AppTab.exercise) { ExerciseView() }
            Tab("Today", systemImage: "calendar", value: AppTab.today) { TodayView() }
            Tab("Statistics", systemImage: "chart.bar", value: AppTab.statistics) { StatisticsView() }
            Tab("Me", systemImage: "person.crop.circle", value: AppTab.me) { ProfileView() }
        }
        .sensoryFeedback(.selection, trigger: model.tab)
        .sheet(isPresented: $model.showsPaywall) {
            PaywallView(onClose: { model.showsPaywall = false })
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.showsPaywall = false }
        }
    }
}
