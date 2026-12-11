import SwiftUI

/// Picks the one screen the app shows: the onboarding questions, the soft paywall, the profile and
/// plan steps, then the app. Screens never navigate to each other; they change `AppModel` and this
/// view follows. The paywall and the player are presented over the app from here too.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        ZStack {
            switch model.stage {
            case .intro:
                OnboardingView(part: .intro)
                    .transition(.opacity)
            case .paywall:
                PaywallView { model.paywallSeen = true }
                    .transition(.opacity)
            case .finish:
                OnboardingView(part: .finish)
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
