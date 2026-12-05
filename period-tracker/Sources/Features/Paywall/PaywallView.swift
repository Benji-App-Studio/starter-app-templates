import SwiftUI

/// The soft paywall, laid out as the reference: a close X, five stars and a rotating review, two
/// proof points, the illustration, "7-DAY FREE TRIAL", the price line and one button with
/// "No payment now" under it. In onboarding it sits before the cycle questions; in the app it opens
/// as a sheet from a locked routine or the report export. With a RevenueCat key and
/// `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown instead.
struct PaywallView: View {
    /// Nil inside onboarding.
    let entry: PaywallEntry?
    let onClose: () -> Void
    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall()
                .overlay(alignment: .topTrailing) {
                    CloseButton(action: onClose).padding(Theme.Spacing.xs)
                }
        } else {
            OfferPaywall(entry: entry, onClose: onClose)
        }
    }
}
