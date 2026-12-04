import SwiftUI

/// Picks the one screen the app shows: onboarding (which ends on the soft paywall), then the app.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if model.onboardingDone {
                MainView()
                    .transition(.opacity)
            } else {
                OnboardingView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.reduced(Motion.screen, reduceMotion: reduceMotion), value: model.onboardingDone)
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
