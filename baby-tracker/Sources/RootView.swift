import SwiftUI

/// Picks the one screen the app shows: onboarding, then the app. The paywall is soft: it opens from
/// the trial banner, the lock on + buttons and Account, and always closes.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .sensoryFeedback(.success, trigger: model.stage) { _, new in new == .app }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
