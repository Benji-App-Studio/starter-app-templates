import SwiftUI

/// The soft paywall, shown once after onboarding and again from any Pro feature or Settings.
/// With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown.
struct PaywallView: View {
    let onClose: () -> Void

    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall(onClose: onClose)
        } else {
            CustomPaywall(onClose: onClose)
        }
    }
}
