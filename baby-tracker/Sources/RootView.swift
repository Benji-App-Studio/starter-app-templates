import SwiftUI

/// Picks the one screen the app shows: onboarding, then the app. The paywall is soft: it opens from the
/// trial card, the lock on the tiles and Account, and always closes.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        DawnSwitch(value: model.stage) { stage in
            switch stage {
            case .onboarding: OnboardingView()
            case .app: MainView()
            }
        }
        .sensoryFeedback(.success, trigger: model.stage) { _, new in new == .app }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
