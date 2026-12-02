import SwiftUI

/// Picks the one screen the app shows: onboarding, then the hard paywall until entitled, then the app.
/// Screens never navigate to each other; they change `AppModel` and this view follows.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(FocusTimer.self) private var timer
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallView()
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
        // The purchase (or restore) going through is a commit worth feeling; nothing else here is.
        .sensoryFeedback(trigger: model.entitled) { old, new in
            !old && new && model.onboardingDone ? .success : nil
        }
        .onChange(of: scenePhase) { _, phase in
            // Catch up on a session that ended while the phone was down.
            if phase == .active { timer.settle() }
        }
    }
}
