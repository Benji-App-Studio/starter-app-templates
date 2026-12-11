import SwiftUI

/// Picks the one screen the app shows: Noa's onboarding chat, the soft paywall, the calories and
/// program steps, then the app. Screens never navigate to each other; they change `AppModel` and
/// this view follows. The paywall is presented over the setup steps from here; class and program pages present
/// their own paywall and player so they also work inside sheets.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        ZStack {
            switch model.stage {
            case .chat:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallView { model.paywallSeen = true }
                    .transition(.opacity)
            case .setup:
                SetupView()
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .sheet(isPresented: $model.showsPaywall) {
            PaywallView { model.showsPaywall = false }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.showsPaywall = false }
        }
        .sensoryFeedback(.success, trigger: model.entitled) { _, new in new }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
