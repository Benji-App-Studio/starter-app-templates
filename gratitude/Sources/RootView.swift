import SwiftUI

/// Picks the one screen the app shows: onboarding, the soft paywall once, the trial welcome, then the app.
/// Screens never navigate to each other at this level; they change `AppModel` and this view follows.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallView(isSheet: false)
                    .transition(.opacity)
            case .trialStarted:
                TrialStartedView()
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
