import SwiftUI

/// Picks the one screen the app shows: onboarding, the soft paywall once, then the app. Screens never
/// navigate to each other; they change `AppModel` and this view follows, behind dealt cards.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        DealSwitch(value: model.stage) { stage in
            switch stage {
            case .onboarding: OnboardingView()
            case .paywall: PaywallView { model.paywallSeen = true }
            case .app: MainView()
            }
        }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
        .haptic(.success, trigger: model.entitled) { _, new in new }
    }
}
