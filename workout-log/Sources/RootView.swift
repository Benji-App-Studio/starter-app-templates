import SwiftUI

/// Picks the one screen the app shows: onboarding, the soft paywall (closable with its X), the welcome
/// pages, then the app.
/// Screens never navigate to each other; they change `AppModel` and this view follows, behind the shutter.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ShutterSwitch(value: model.stage) { stage in
            switch stage {
            case .onboarding: OnboardingView()
            case .paywall: PaywallView()
            case .welcome: WelcomeView()
            case .app: MainView()
            }
        }
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in
            !old && new && model.onboardingDone
        }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
