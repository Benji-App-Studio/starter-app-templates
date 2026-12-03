import SwiftUI

/// Picks the one screen the app shows: onboarding, then the paywall once, then the app. The paywall
/// is soft: closing it opens the app, and Pro features raise it again as a sheet through
/// `AppModel.paywallRequest`. Screens never navigate to each other; they change `AppModel`.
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
        .sheet(isPresented: $model.paywallRequest) {
            PaywallView { model.paywallRequest = false }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.paywallRequest = false }
        }
        .sensoryFeedback(trigger: model.entitled) { old, new in
            !old && new ? .success : nil
        }
        .sensoryFeedback(.success, trigger: model.moodsLogged)
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
