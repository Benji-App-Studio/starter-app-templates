import SwiftUI

/// Picks the one screen the app shows: onboarding, then the paywall pages (soft: they can be
/// closed), then the app. Screens never navigate to each other; they change `AppModel`.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallFlowView()
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in !old && new }
        .sensoryFeedback(.success, trigger: model.toast) { _, new in new != nil }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
