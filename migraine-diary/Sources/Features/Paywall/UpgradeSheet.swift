import SwiftUI

/// The paywall over the app, opened from a locked card, Discover or Profile.
struct UpgradeSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store

    var body: some View {
        Group {
            if store.showsDashboardPaywall {
                DashboardPaywall()
            } else {
                PlansView(onClose: close)
            }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { close() }
        }
    }

    private func close() {
        model.showsUpgrade = false
    }
}
