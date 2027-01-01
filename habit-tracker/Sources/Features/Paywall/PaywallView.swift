import SwiftUI

/// The soft price page: after the first run, from You and Settings, and whenever something locked is
/// tapped, which it then names. `onClose` is the X. With a RevenueCat key and
/// `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown instead.
struct PaywallView: View {
    let feature: ProFeature
    /// Right after the first run the sheet on the press comes along.
    var isFirstRun = false
    let onClose: () -> Void

    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall()
                .onDisappear(perform: onClose)
        } else {
            CustomPaywall(feature: feature, isFirstRun: isFirstRun, onClose: onClose)
        }
    }
}
