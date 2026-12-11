import SwiftData
import SwiftUI

/// Picks the one screen the app shows: onboarding, then the soft paywall, then the app. Screens
/// never navigate to each other; they change `AppModel` and this view follows.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context

    var body: some View {
        @Bindable var model = model
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallFlow()
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .sheet(isPresented: $model.showsUpgrade) {
            UpgradeSheet()
        }
        .fullScreenCover(isPresented: $model.showsPlusWelcome) {
            PlusWelcomeView()
        }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
        .task(id: model.stage) {
            ItemCatalog.seedIfNeeded(in: context, region: model.region)
        }
    }
}
