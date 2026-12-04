import SwiftUI

/// The plan page's pinned dock: the terms of the picked plan, the purchase button, then Restore,
/// Terms and Privacy. On a purchase that unlocks Pro it remembers the trial length for the Pro tour,
/// calls `onPurchased`, then asks for notifications and schedules the trial reminder.
struct PlanDock: View {
    let checkout: PlanCheckout
    let onPurchased: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL

    private var plan: Plan? { checkout.selectedPlan(in: store.plans) }

    private var note: String? {
        guard let plan else { return nil }
        let terms = PaywallConfig.terms(price: plan.displayPrice, period: plan.period, trialDays: plan.trialDays)
        return plan.trialDays == nil ? terms : "✓ No payment now\n\(terms)"
    }

    var body: some View {
        ActionDock(
            note: note,
            title: PaywallConfig.cta(trialDays: plan?.trialDays),
            isEnabled: plan != nil,
            isLoading: store.isWorking,
            action: purchase
        ) {
            Button("Restore", action: restore)
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.Size.tapTarget)
            Button("Terms") { openURL(AppConfig.termsURL) }
                .foregroundStyle(Theme.muted)
                .frame(minHeight: Theme.Size.tapTarget)
            Button("Privacy") { openURL(AppConfig.privacyURL) }
                .foregroundStyle(Theme.muted)
                .frame(minHeight: Theme.Size.tapTarget)
        }
        .disabled(store.isWorking)
        .animation(Motion.step, value: note)
    }

    private func purchase() {
        guard let plan else { return }
        let trialDays = plan.trialDays
        let daysBefore = model.trialReminderDays
        checkout.error = nil
        Task {
            if let message = await store.purchase(plan.id) {
                checkout.error = message
                return
            }
            guard model.entitled else { return }
            UserDefaults.standard.set(trialDays ?? 0, forKey: PaywallConfig.trialStartedKey)
            onPurchased()
            if let trialDays, await Reminders.requestAuthorization() {
                await Reminders.scheduleTrialReminder(daysBefore: daysBefore, trialDays: trialDays)
            }
        }
    }

    private func restore() {
        Task {
            let notice = await store.restore()
            if model.entitled {
                UserDefaults.standard.set(0, forKey: PaywallConfig.trialStartedKey)
                onPurchased()
            } else {
                checkout.notice = notice
            }
        }
    }
}
