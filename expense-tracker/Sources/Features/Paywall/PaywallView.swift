import SwiftUI

/// The hard paywall: no close button and no way past it except a purchase or a restore.
/// With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown.
struct PaywallView: View {
    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall()
        } else {
            StatementPaywall()
        }
    }
}
