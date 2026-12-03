import SwiftUI

/// Picks the one screen the app shows: onboarding, the paywall (closable), Dozy's tour, then the
/// app. Screens never navigate to each other; they change `AppModel` and this view follows.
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
            case .tour:
                TourView()
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        // The purchase or restore that opens the app is the one commit worth feeling.
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in !old && new }
        // The night pages are always dark; the app follows the person's choice.
        .preferredColorScheme(model.stage == .app ? model.appearance.colorScheme : .dark)
        .tint(Theme.accent)
    }
}
