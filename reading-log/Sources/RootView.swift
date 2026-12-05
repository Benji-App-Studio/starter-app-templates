import SwiftUI

/// Picks what the app shows: the first-run flow (which carries the soft paywall and the one-time
/// offer inside it), then the app. Screens never navigate to each other; they change `AppModel`.
/// The look picked in Appearance is handed to every colour token from here.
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
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in !old && new }
        .sensoryFeedback(.warning, trigger: model.lockedTaps)
        .environment(\.palette, model.palette)
        .dynamicTypeSize(...Theme.typeLimit)
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
