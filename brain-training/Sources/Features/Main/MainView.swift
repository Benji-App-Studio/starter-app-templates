import SwiftUI

/// The app: Games, Workout, Tests and Brain, the plans sheet, and the achievement banner on top.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Games", systemImage: "gamecontroller.fill", value: AppTab.games) {
                GamesView()
            }
            Tab("Workout", systemImage: "figure.run", value: AppTab.workout) {
                WorkoutView()
            }
            Tab("Tests", systemImage: "list.clipboard.fill", value: AppTab.tests) {
                TestsView()
            }
            Tab("Brain", systemImage: "brain.head.profile", value: AppTab.brain) {
                BrainView()
            }
        }
        .sensoryFeedback(.selection, trigger: model.tab)
        .sheet(item: $model.presentedPaywall) { _ in
            OfferView(onClose: { model.presentedPaywall = nil }, onDone: { model.presentedPaywall = nil })
        }
        .overlay(alignment: .top) {
            AchievementToastHost()
        }
    }
}
