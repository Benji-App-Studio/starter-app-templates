import SwiftUI

/// Picks the one screen the app shows: onboarding, then the hard paywall until entitled, then the app.
/// Screens never navigate to each other; they change `AppModel` and this view crossfades.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallView()
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        // A purchase or restore that unlocks the app is a commit worth feeling.
        .sensoryFeedback(trigger: model.stage) { old, new in
            old == .paywall && new == .app ? .success : nil
        }
        .preferredColorScheme(model.appearance.colorScheme)
        // The chrome stays ink; the accent belongs to the ring and today.
        .tint(Theme.ink)
    }
}
