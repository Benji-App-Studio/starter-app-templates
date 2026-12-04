import SwiftUI

/// Picks the one screen the app shows: onboarding, the skippable paywall, then the app. Screens
/// never navigate to each other; they change `AppModel` and this view crossfades. The passcode lock
/// and toasts sit on top of everything.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(PasscodeStore.self) private var passcode
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallView { model.paywallDismissed = true }
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
            if passcode.isLocked && model.stage == .app {
                PasscodeLockView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .toastHost()
        .animation(Motion.screen, value: model.stage)
        .animation(Motion.quick, value: passcode.isLocked)
        // The purchase or restore that opens the app is the one commit worth feeling.
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in !old && new }
        .onChange(of: model.entitled) { _, entitled in
            if entitled && model.trialStartedAt == nil { model.trialStartedAt = .now }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { passcode.lockIfNeeded() }
        }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
