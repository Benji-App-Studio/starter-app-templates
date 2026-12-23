import SwiftUI

/// The paywall over the app, opened from a locked step, the offer badge or Settings.
struct UpgradeSheet: View {
    let entry: PaywallEntry

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store

    var body: some View {
        Group {
            switch entry {
            case .plans:
                if store.showsDashboardPaywall {
                    DashboardPaywall()
                } else {
                    PlansView(onClose: close)
                }
            case .offer:
                SpecialOfferView(onClose: close)
            }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { close() }
        }
    }

    private func close() {
        model.presentedPaywall = nil
    }
}
