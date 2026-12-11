import SwiftUI

/// Picks the one screen the app shows: onboarding, then the hard paywall until entitled, then the app.
/// Screens never navigate to each other; they change `AppModel` and this view follows.
struct RootView: View {
    @Environment(AppModel.self) private var model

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
    }
}

/// The signed-in app. A niche replaces `HomeView` and adds tabs here (three or four at most).
struct MainView: View {
    var body: some View {
        TabView {
            Tab("Home", systemImage: "square.text.square") {
                HomeView()
            }
            Tab("Settings", systemImage: "gearshape") {
                SettingsView()
            }
        }
    }
}
