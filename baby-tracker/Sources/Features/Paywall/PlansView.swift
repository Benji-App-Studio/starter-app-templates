import SwiftUI

/// The subscription options. Soft: it always has a close button, and closes itself once subscribed.
/// With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown.
struct PlansView: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if store.showsDashboardPaywall {
                DashboardPaywall()
            } else {
                CustomPlans()
            }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { dismiss() }
        }
    }
}
