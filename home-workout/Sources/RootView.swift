import SwiftUI

/// Picks the one screen the app shows: the onboarding questions, the soft paywall, the profile and
/// plan steps, then the app. Screens never navigate to each other; they change `AppModel` and this
/// view follows. The paywall and the player are presented over the app from here too.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var model = model
        let change = Motion.stepTransition(reduceMotion: reduceMotion)
        ZStack {
            Theme.background.ignoresSafeArea()
            switch model.stage {
            case .intro:
                OnboardingView(part: .intro)
                    .transition(change)
            case .paywall:
                PaywallView { model.paywallSeen = true }
                    .transition(change)
            case .finish:
                OnboardingView(part: .finish)
                    .transition(change)
            case .app:
                MainView()
                    .transition(change)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .sheet(isPresented: $model.showsPaywall) {
            PaywallView { model.showsPaywall = false }
        }
        .fullScreenCover(item: $model.launch) { launch in
            PlayerView(launch: launch)
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.showsPaywall = false }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { model.refreshToday() }
        }
        // Midnight, or a new time zone, while the app is open.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            model.refreshToday()
        }
        .sensoryFeedback(.success, trigger: model.entitled) { _, new in new }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }
}
