import SwiftUI

/// The soft paywall: a close button, Restore, three plans. Shown once after onboarding and from
/// every Pro lock. With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the dashboard
/// paywall is shown instead.
struct PaywallView: View {
    @Environment(PurchaseStore.self) private var store
    var reason: ProRequest.Reason = .overview
    let onClose: () -> Void

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall(onClose: onClose)
        } else {
            CustomPaywall(reason: reason, onClose: onClose)
        }
    }
}
