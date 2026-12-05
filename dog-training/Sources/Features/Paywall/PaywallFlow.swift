import SwiftUI

/// What follows onboarding: the plans (soft, with an X), then "Stay on track!" to set up training
/// reminders, then the app. Someone already subscribed goes straight to the reminders.
struct PaywallFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: PaywallStep = .plans

    var body: some View {
        ZStack {
            switch step {
            case .plans:
                PlansView(onClose: { step = .reminders }, onPurchased: { step = .reminders })
            case .reminders:
                ReminderSetupView(onDone: finish)
            }
        }
        .id(step)
        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        .animation(Motion.screen, value: step)
        .background(Theme.background.ignoresSafeArea())
        .onAppear { if model.entitled { step = .reminders } }
    }

    private func finish() {
        model.paywallDismissed = true
    }
}
