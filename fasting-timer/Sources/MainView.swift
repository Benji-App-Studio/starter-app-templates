import SwiftUI

/// The app: five tabs as in the reference (Today, Fast, Meals, Score and the person's name). A
/// paywall opened from inside the app comes up as a sheet.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Today", systemImage: "sun.max", value: AppTab.today) { TodayView() }
            Tab("Fast", systemImage: "timer", value: AppTab.fast) { FastView() }
            Tab("Meals", systemImage: "fork.knife", value: AppTab.meals) { MealsView() }
            Tab("Score", systemImage: "gauge.with.dots.needle.67percent", value: AppTab.score) { ScoreView() }
            Tab(model.profile.name, systemImage: "person.crop.circle", value: AppTab.profile) { ProfileView() }
        }
        .sensoryFeedback(.selection, trigger: model.tab)
        .sheet(item: $model.presentedPaywall) { entry in
            switch entry {
            case .plans: PlansView { model.presentedPaywall = nil }
            case .offer: OfferView { model.presentedPaywall = nil }
            }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.presentedPaywall = nil }
        }
    }
}
