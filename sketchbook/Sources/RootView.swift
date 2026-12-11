import SwiftUI

/// Picks the one screen the app shows: onboarding, the first paywall (closable), then Home.
/// Screens never navigate to each other; they change `AppModel` and this view follows.
/// There is no tab bar: Home is a desk of journals and everything else opens from it.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallView { model.paywallDismissed = true }
                    .transition(.opacity)
            case .app:
                HomeView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .preferredColorScheme(model.appearance.colorScheme)
        .dynamicTypeSize(...Theme.typeLimit)
        .tint(Theme.accent)
    }
}
