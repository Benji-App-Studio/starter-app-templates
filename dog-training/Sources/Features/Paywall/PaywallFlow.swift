import SwiftUI

/// What follows onboarding: the plans (soft, with an X), then "Stay on track!" to set up training
/// reminders, then the app. Someone already subscribed goes straight to the reminders.
struct PaywallFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: PaywallStep?

    var body: some View {
        ZStack {
            switch step ?? (model.entitled ? .reminders : .plans) {
            case .plans:
                PlansView(onClose: showReminders)
                    .transition(TimeSlide(forward: true))
            case .reminders:
                ReminderSetupView { model.paywallDismissed = true }
                    .transition(TimeSlide(forward: true))
            }
        }
        .background(Theme.background.ignoresSafeArea())
        // Kept from the start: a purchase must not take the page away before its thank-you.
        .onAppear { step = model.entitled ? .reminders : .plans }
    }

    private func showReminders() {
        withAnimation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion)) { step = .reminders }
    }
}
