import SwiftUI

/// After onboarding: try Pro for free, the trial reminder (which asks for notification permission),
/// then the offer. Soft: the X on any page opens the app.
struct PaywallFlowView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0

    private var trialDays: Int {
        store.plan(PaywallConfig.defaultPlan)?.trialDays
            ?? PaywallConfig.plans.first { $0.id == PaywallConfig.defaultPlan }?.mockTrialDays ?? 3
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            switch page {
            case 0:
                PaywallIntroPage(onContinue: { page = 1 }, onClose: close)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            case 1:
                PaywallReminderPage(trialDays: trialDays, onContinue: askThenOffer, onClose: close)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            default:
                OfferView(onClose: close, onDone: close)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
        .motion(Motion.screen, value: page)
    }

    private func askThenOffer() {
        Task {
            _ = await Reminders.requestPermission()
            page = 2
        }
    }

    private func close() {
        model.paywallDismissed = true
    }
}
