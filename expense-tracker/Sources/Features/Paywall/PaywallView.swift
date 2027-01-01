import SwiftUI

/// The price page: once after the first run, from Settings, and whenever a locked thing is tapped,
/// which it then names. It can always be closed. With a RevenueCat key and
/// `PaywallConfig.style == .revenueCat` the paywall of the dashboard is shown instead.
struct PaywallView: View {
    let feature: PremiumFeature
    var isFirstRun = false
    let onClose: () -> Void

    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall(onClose: onClose)
        } else {
            CustomPaywall(feature: feature, isFirstRun: isFirstRun, onClose: onClose)
        }
    }
}

extension View {
    /// The price page over a sheet, for the locked thing that was tapped.
    func pricePage(_ feature: Binding<PremiumFeature?>) -> some View {
        sheet(item: feature) { item in
            PaywallView(feature: item) { feature.wrappedValue = nil }
        }
    }
}
