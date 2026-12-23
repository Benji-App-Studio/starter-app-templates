import SwiftUI

/// Picks the one screen the app shows: the quiz, the soft paywall, the two set-up pages after
/// it, then the app. Screens never navigate to each other; they change `AppModel`.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView().transition(.opacity)
            case .paywall:
                PaywallFlow().transition(.opacity)
            case .setup:
                SetupFlow().transition(.opacity)
            case .app:
                MainView().transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in !old && new }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
