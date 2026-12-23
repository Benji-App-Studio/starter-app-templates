import SwiftUI

/// Picks the one screen the app shows: onboarding, the soft paywall once, then the app.
/// Screens never navigate to each other; they change `AppModel` and this view follows.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallView { model.paywallSeen = true }
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
        .haptic(.success, trigger: model.entitled) { _, new in new }
    }
}
