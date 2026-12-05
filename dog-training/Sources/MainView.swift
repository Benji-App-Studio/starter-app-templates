import SwiftData
import SwiftUI

/// The app: four tabs as in the reference, with Walks in place of the chat assistant. The dog's
/// profile opens from the avatar on every tab; a paywall opened from inside the app is a sheet.
/// The sound player's mini bar sits above the tab bar on every tab while a sound plays.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query private var mastered: [MasteredCommand]

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("My plan", systemImage: "point.topright.arrow.triangle.backward.to.point.bottomleft.scurvepath", value: AppTab.plan) {
                PlanView().miniPlayerInset()
            }
            Tab("Explore", systemImage: "book", value: AppTab.explore) { ExploreView().miniPlayerInset() }
            Tab("Wellbeing", systemImage: "leaf", value: AppTab.wellbeing) { WellbeingView().miniPlayerInset() }
            Tab("Walks", systemImage: "figure.walk", value: AppTab.walks) { WalksView().miniPlayerInset() }
        }
        .sensoryFeedback(.selection, trigger: model.tab)
        .sheet(item: $model.presentedPaywall) { _ in
            PlansView { model.presentedPaywall = nil }
        }
        .fullScreenCover(isPresented: $model.showsProfile) {
            ProfileView()
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.presentedPaywall = nil }
        }
        .task { seedKnownCommands() }
    }

    /// Commands picked in onboarding start as mastered, once.
    private func seedKnownCommands() {
        let have = Set(mastered.map(\.commandID))
        for id in model.dog.knownCommands where !have.contains(id) {
            context.insert(MasteredCommand(commandID: id))
        }
    }
}
