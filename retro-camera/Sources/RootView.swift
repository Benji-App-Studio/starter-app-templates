import SwiftUI

/// Picks the one screen the app shows: onboarding, then the soft paywall (until closed or
/// subscribed), then the app. Screens never navigate to each other; they change `AppModel`. The
/// change happens behind closed aperture blades.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(StudioModel.self) private var studio
    @State private var curtain = ApertureCurtain()
    /// The stage on screen. It follows `model.stage` once the blades are closed.
    @State private var shown: AppModel.Stage?

    private var isDarkroom: Bool {
        switch shown ?? model.stage {
        case .onboarding: true
        case .paywall: false
        case .app: studio.tab == .camera
        }
    }

    var body: some View {
        ZStack {
            switch shown ?? model.stage {
            case .onboarding: OnboardingView()
            case .paywall: PaywallView(fullChain: true) { model.paywallDismissed = true }
            case .app: MainView()
            }
            if curtain.isMoving {
                ApertureCover(openness: curtain.openness)
                    .transition(.identity)
            }
        }
        .allowsHitTesting(!curtain.isMoving)
        .onAppear { shown = model.stage }
        .onChange(of: model.stage) {
            Task { await curtain.cover { shown = model.stage } }
        }
        .appColorScheme(isDarkroom: isDarkroom)
        .tint(Theme.accent)
        .sensoryFeedback(.success, trigger: model.entitled) { _, now in now }
    }
}
