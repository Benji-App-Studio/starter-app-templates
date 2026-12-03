import SwiftUI

/// Picks the one screen the app shows: onboarding, then the soft paywall once, then the app.
/// Screens never navigate to each other at this level; they change `AppModel` and this view follows.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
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
        .sensoryFeedback(trigger: model.entitled) { old, new in
            !old && new && model.haptics ? .success : nil
        }
        .sensoryFeedback(.success, trigger: model.loggedTick) { _, _ in model.haptics }
        .sheet(isPresented: $model.presentsPaywall) {
            PaywallView { model.presentsPaywall = false }
        }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
