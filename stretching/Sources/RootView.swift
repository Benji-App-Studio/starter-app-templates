import SwiftUI

/// Picks what the app shows: everything before the app in one room (`OnboardingView`: questions, first
/// stretch, plan, paywall, start), then the app. Screens never navigate to each other; they change
/// `AppModel` and this view follows. Class and program pages present their own paywall and player, so
/// they also work inside sheets.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            // Home is ready behind the last step, so it can come in at once.
            if model.stage == .app || model.stage == .setup {
                MainView()
                    .accessibilityHidden(model.stage != .app)
                    .transition(.opacity)
            }
            if model.stage != .app {
                OnboardingView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage == .app)
        .sensoryFeedback(.success, trigger: model.entitled) { _, new in new }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
        .modifier(NowClock())
    }
}
