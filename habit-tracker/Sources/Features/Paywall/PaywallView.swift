import SwiftUI

/// The soft paywall: after onboarding, from Settings, and whenever a Pro feature is tapped. `onClose`
/// is the X. With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the dashboard paywall
/// is shown instead.
struct PaywallView: View {
    let onClose: () -> Void

    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall()
                .onDisappear(perform: onClose)
        } else {
            CustomPaywall(onClose: onClose)
        }
    }
}
