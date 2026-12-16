import SwiftUI

/// The wheel's offer on the Journal, counting down from the same deadline as the offer screen.
/// Gone once it runs out, once subscribed, or when dismissed.
struct OfferCard: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    let onOpen: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            if let remaining = model.offerRemaining(at: timeline.date), !model.offerCardHidden {
                let offer = store.plan(.offer)
                Button(action: onOpen) {
                    VStack(spacing: Theme.Spacing.sm) {
                        Text("Special Offer")
                            .font(Theme.Typeface.displaySmall)
                            .foregroundStyle(Theme.ink)
                        OfferCountdown(remaining: remaining)
                        HStack(spacing: Theme.Spacing.xs) {
                            Text(offer.map { "\($0.displayPricePerMonth) /month" } ?? "$0.00 /month")
                                .font(Theme.Typeface.bodyBold)
                            Text(offer.map { "· 12 months for \($0.displayPrice)" } ?? "· 12 months")
                                .font(Theme.Typeface.footnote)
                                .opacity(0.75)
                        }
                        .foregroundStyle(Theme.onButton)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.target)
                        .background(Theme.button, in: .capsule)
                        .redacted(reason: offer == nil ? .placeholder : [])
                    }
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: .infinity)
                    .background(Theme.skyTint)
                    .overlay(alignment: .topLeading) { CornerRibbon(text: "-\(OfferMath.discountPercent(store: store))%") }
                    .clipShape(.rect(cornerRadius: Theme.Radius.card))
                }
                .buttonStyle(PressStyle())
                .accessibilityHint("Opens the offer")
                .overlay(alignment: .topTrailing) {
                    IconButton(title: "Hide offer", systemImage: "xmark") { model.offerCardHidden = true }
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.muted)
                }
            }
        }
    }
}
