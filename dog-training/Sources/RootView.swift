import SwiftUI

/// Picks the one screen the app shows: onboarding, then the plans and reminder setup, then the app.
/// Screens never navigate to each other; they change `AppModel`, and Biscuit pulls his bandana over the change.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        BandanaSwitch(value: model.stage) { stage in
            switch stage {
            case .onboarding: OnboardingView()
            case .paywall: PaywallFlow()
            case .app: MainView()
            }
        }
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in !old && new }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
