import SwiftUI

/// What follows onboarding: the soft paywall. Its X opens the app with the free diary; buying
/// unlocks Plus straight away through `AppModel.entitled`.
struct PaywallFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall()
                .overlay(alignment: .topLeading) {
                    Button("Close", systemImage: "xmark", action: close)
                        .labelStyle(.iconOnly)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                }
        } else {
            PlansView(onClose: close)
        }
    }

    private func close() {
        model.paywallDismissed = true
    }
}
