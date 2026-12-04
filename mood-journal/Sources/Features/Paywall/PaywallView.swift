import SwiftUI

/// The soft paywall: Skip opens the app, locked tests bring it back. With a RevenueCat key and
/// `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown instead.
struct PaywallView: View {
    @Environment(PurchaseStore.self) private var store
    let close: () -> Void

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall(close: close)
        } else {
            TrialPaywall(close: close)
        }
    }
}
