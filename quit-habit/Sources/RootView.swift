import SwiftUI

/// Picks the one screen the app shows: onboarding (which ends on the soft paywall), then the app. The
/// change between them happens behind the cloud curtain.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @State private var curtain = CloudCurtain()

    var body: some View {
        ZStack {
            if model.onboardingDone {
                MainView()
            } else {
                OnboardingView()
            }
            if curtain.isMoving {
                CloudBank(progress: curtain.progress)
                    .transition(.identity)
            }
        }
        .allowsHitTesting(!curtain.isMoving)
        .environment(curtain)
        // The one place the reminder is set, so a new name or a permission changed in iOS Settings
        // reaches it too.
        .task(id: ReminderScheduler.Request(settings: model.reminder, name: model.profile.displayName, isActive: scenePhase == .active)) {
            await ReminderScheduler.apply(model.reminder, name: model.profile.displayName)
        }
        .appColorScheme()
        .tint(Theme.accent)
    }
}
