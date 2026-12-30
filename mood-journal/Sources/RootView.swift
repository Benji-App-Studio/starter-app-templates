import SwiftData
import SwiftUI

/// Picks the one screen the app shows: onboarding, the skippable paywall, then the app. Screens
/// never navigate to each other; they change `AppModel` and this view crossfades. The passcode lock
/// lives in `PrivacyWindow`, above every sheet; toasts sit on top of this view.
struct RootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model
    @Environment(PasscodeStore.self) private var passcode
    @Environment(ProfileStore.self) private var profile
    @Environment(FeelingStore.self) private var feelings
    @Environment(ReminderStore.self) private var reminders
    @State private var privacy = PrivacyWindow()
    /// The app starts locked: nothing is drawn under the lock until the first unlock.
    @State private var opened = false

    var body: some View {
        ZStack {
            if isLocked && !opened {
                Theme.paper.ignoresSafeArea()
            } else {
                stage
                    .onAppear { opened = true }
            }
        }
        .toastHost()
        .animation(Motion.screen, value: model.stage)
        // The purchase or restore that opens the app is the one commit worth feeling.
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in !old && new }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { passcode.lockIfNeeded() }
            if phase == .active { model.refreshToday() }
        }
        .onChange(of: isShielded, initial: true) { _, shielded in
            if shielded { privacy.show(shield) } else { privacy.hide() }
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: .NSCalendarDayChanged).map({ _ in () }) {
                model.refreshToday()
            }
        }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }

    @ViewBuilder
    private var stage: some View {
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
    }

    private var isLocked: Bool { passcode.isLocked && model.stage == .app }

    /// Locked, or on the way to the background with a passcode set.
    private var isShielded: Bool {
        isLocked || (passcode.isEnabled && model.stage == .app && scenePhase != .active)
    }

    /// The window is outside this view's tree, so it gets the stores by hand.
    private var shield: some View {
        PrivacyShield()
            .environment(model)
            .environment(passcode)
            .environment(profile)
            .environment(feelings)
            .environment(reminders)
            .environment(\.modelContext, context)
    }
}
