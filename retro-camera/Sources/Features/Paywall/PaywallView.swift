import SwiftUI

/// The soft paywall. After onboarding it runs four steps (offer, trial reminder,
/// how the trial works, plans); from a locked film or tool it opens straight on the plans.
/// Either way it can be closed. With a RevenueCat key and `PaywallConfig.style == .revenueCat`,
/// the dashboard paywall is shown instead.
struct PaywallView: View {
    var fullChain = false
    let onClose: () -> Void

    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall()
                .overlay(alignment: .topLeading) {
                    GlyphButton(title: "Close", symbol: "xmark", tint: Theme.secondary, action: onClose)
                }
        } else {
            TrialPaywall(startStep: fullChain ? .offer : .plans, onClose: onClose)
        }
    }
}
