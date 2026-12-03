import SwiftUI

/// The soft paywall: after onboarding, and again whenever a locked sound or mix is tapped.
/// The X closes it (`onClose`); the free sounds stay playable. With a RevenueCat key and
/// `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown under the same X.
struct PaywallView: View {
    let onClose: () -> Void
    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall()
                .overlay(alignment: .topLeading) {
                    SkyCloseButton(action: onClose)
                        .padding(Theme.Spacing.xs)
                }
        } else {
            CustomPaywall(onClose: onClose)
        }
    }
}
