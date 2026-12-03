import SwiftUI

/// What a lock opens: the wheel's offer while its timer runs, otherwise the paywall. Closes itself
/// once the person subscribes.
struct UpsellSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if model.offerRemaining() != nil {
                OfferView { dismiss() }
            } else {
                PaywallView { dismiss() }
            }
        }
        .onChange(of: model.entitled) { _, entitled in if entitled { dismiss() } }
    }
}
