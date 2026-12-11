import SwiftUI

/// Picks the one screen the app shows: Noa's onboarding chat, the soft paywall, the calories and
/// program steps, then the app. Screens never navigate to each other; they change `AppModel` and
/// this view follows. The paywall and the player are presented over the app from here too.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        ZStack {
            switch model.stage {
            case .chat:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallView { model.paywallSeen = true }
                    .transition(.opacity)
            case .setup:
                SetupView()
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .sheet(isPresented: $model.showsPaywall) {
            PaywallView { model.showsPaywall = false }
        }
        .fullScreenCover(item: $model.launch) { launch in
            PlayerView(launch: launch)
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.showsPaywall = false }
        }
        .sensoryFeedback(.success, trigger: model.entitled) { _, new in new }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
