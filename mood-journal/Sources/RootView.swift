import SwiftData
import SwiftUI

/// Picks the one screen the app shows: onboarding, the skippable paywall, then the app. Screens
/// never navigate to each other; they change `AppModel` and the next one comes in behind a tide. The
/// passcode lock lives in `PrivacyWindow`, above every sheet; toasts sit on top of this view.
struct RootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model
    @Environment(PasscodeStore.self) private var passcode
    @Environment(ProfileStore.self) private var profile
    @Environment(FeelingStore.self) private var feelings
    @Environment(ReminderStore.self) private var reminders
    @State private var privacy = PrivacyWindow()
    /// The app starts locked: nothing is drawn under the lock until the first unlock.
    @State private var opened = false
    /// The stage on screen. It follows `model.stage` once the tide covers the screen.
    @State private var shownStage: AppModel.Stage?
    /// 0 is no tide, 1 is a covered screen, 2 is gone again.
    @State private var tide = 0.0
    /// The first tab bar and lists of a launch take iOS a second to build; later ones are quick. They
    /// are built once behind the paywall, so the tide does not stop over a covered screen.
    @State private var buildsApp = false

    var body: some View {
        ZStack {
            if isLocked && !opened {
                Theme.paper.ignoresSafeArea()
            } else {
                stage
                    .onAppear { opened = true }
            }
            if tide > 0 {
                TideCurtain(progress: tide)
            }
        }
        .toastHost()
        .onChange(of: model.stage, initial: true) { turn() }
        .onChange(of: model.behindTide != nil) { _, waits in if waits { turn() } }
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
        let current = shownStage ?? model.stage
        if current == .app || (current == .paywall && buildsApp) {
            MainView(isShown: current == .app && tide == 0)
                .opacity(current == .app ? 1 : 0)
                .allowsHitTesting(current == .app)
                .accessibilityHidden(current != .app)
                .transition(.opacity)
        }
        switch current {
        case .onboarding:
            OnboardingView()
                .transition(.opacity)
        case .paywall:
            PaywallView { model.paywallDismissed = true }
                .transition(.opacity)
                .task { await buildAppOnce() }
        case .app:
            EmptyView()
        }
    }

    private func buildAppOnce() async {
        // After the paywall has arrived. Then off again, so VoiceOver finds only the paywall.
        try? await Task.sleep(for: .seconds(1.6))
        if !Task.isCancelled { buildsApp = true }
        try? await Task.sleep(for: .seconds(0.5))
        buildsApp = false
    }

    /// Changes the stage, and does any waiting work, behind a rising tide; under Reduce Motion, with a fade.
    private func turn() {
        guard let shownStage else {
            shownStage = model.stage
            return
        }
        // One tide at a time: a second change while it runs is picked up when the screen is covered.
        guard shownStage != model.stage || model.behindTide != nil, tide == 0 else { return }
        guard !reduceMotion else {
            model.finishTurn()
            withAnimation(Motion.respecting(true, Motion.card)) { self.shownStage = model.stage }
            return
        }
        tide = 0.001
        withAnimation(.easeIn(duration: Motion.tide)) { tide = 1 } completion: {
            model.finishTurn()
            self.shownStage = model.stage
            withAnimation(.easeOut(duration: Motion.tide * 1.3)) { tide = 2 } completion: { tide = 0 }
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
