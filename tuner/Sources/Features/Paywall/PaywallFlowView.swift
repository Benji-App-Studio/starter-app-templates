import SwiftUI

/// After onboarding: try it free, the trial reminder (which asks for notification permission), how
/// the trial works, then the plans. Soft: the X on any page opens the app.
struct PaywallFlowView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0

    private var trialPlan: Plan? {
        store.plan(PaywallConfig.defaultPlan)
    }

    private var trialDays: Int {
        trialPlan?.trialDays ?? PaywallConfig.plans.first { $0.id == PaywallConfig.defaultPlan }?.mockTrialDays ?? 3
    }

    /// "3 days free, then $6.99/week".
    private var trialLine: String {
        guard let plan = trialPlan else { return "\(trialDays) days free" }
        return "\(trialDays) days free, then \(plan.displayPrice)/week"
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            Group {
                switch page {
                case 0:
                    PaywallIntroPage(trialLine: trialLine, onContinue: { page = 1 }, onClose: close)
                case 1:
                    PaywallReminderPage(trialLine: trialLine, onContinue: askThenTimeline, onClose: close)
                case 2:
                    PaywallTimelinePage(trialDays: trialDays, trialLine: trialLine, onContinue: { page = 3 }, onClose: close)
                default:
                    OfferView(onClose: close, onDone: close)
                }
            }
            .id(page)
            .transition(Motion.pageTransition(reduceMotion: reduceMotion))
        }
        .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: page)
    }

    private func askThenTimeline() {
        Task {
            _ = await Reminders.requestPermission()
            page = 2
        }
    }

    private func close() {
        model.paywallDismissed = true
    }
}
