import SwiftUI

/// What follows onboarding: the plans (soft, with an X), then the special offer, then the app.
/// Buying either plan unlocks the app straight away through `AppModel.entitled`.
struct PaywallFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsOffer = false

    var body: some View {
        ZStack {
            if showsOffer {
                SpecialOfferView(onClose: { model.paywallDismissed = true })
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else if store.showsDashboardPaywall {
                DashboardPaywall()
                    .overlay(alignment: .topTrailing) {
                        Button("Close", systemImage: "xmark") { showsOffer = true }
                            .labelStyle(.iconOnly)
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    }
            } else {
                PlansView(onClose: { showsOffer = true })
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
        .animation(Motion.screen, value: showsOffer)
    }
}
