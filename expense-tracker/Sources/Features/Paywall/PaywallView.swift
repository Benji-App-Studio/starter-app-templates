import SwiftUI

/// The soft paywall: shown once after onboarding and whenever a premium feature is tapped. It can
/// always be closed. With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the dashboard
/// paywall is shown instead.
struct PaywallView: View {
    let close: () -> Void
    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall()
        } else {
            LifetimePaywall(close: close)
        }
    }
}
