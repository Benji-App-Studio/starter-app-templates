import SwiftUI

/// Picks the one screen the app shows: onboarding, then the soft paywall (until closed or
/// subscribed), then the app. Screens never navigate to each other; they change `AppModel`.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallView(fullChain: true) { model.paywallDismissed = true }
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
        .sensoryFeedback(.success, trigger: model.entitled) { _, now in now }
    }
}
