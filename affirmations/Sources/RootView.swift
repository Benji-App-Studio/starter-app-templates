import SwiftUI

/// Picks the one screen the app shows: onboarding, the soft paywall until it is closed or bought,
/// the two widget pages once, then the feed. Screens never navigate to each other; they change
/// `AppModel` and this view follows.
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
            case .widgets:
                WidgetTourView()
                    .transition(.opacity)
            case .app:
                FeedView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in !old && new }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
