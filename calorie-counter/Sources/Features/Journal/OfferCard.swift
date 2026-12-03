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
                Button(action: onOpen) {
                    HStack(spacing: Theme.Spacing.md) {
                        Art("offer-gift", height: 56).frame(width: 56)
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text("Special Offer")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Text("\(OfferMath.discountPercent(store: store))% off · ends in \(Duration.seconds(Int(remaining)).formatted(.time(pattern: .minuteSecond)))")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.body)
                                .monospacedDigit()
                        }
                        Spacer(minLength: Theme.Spacing.xl)
                    }
                    .padding(Theme.Spacing.md)
                    .background(Theme.peach, in: .rect(cornerRadius: Theme.Radius.card))
                }
                .buttonStyle(.plain)
                .overlay(alignment: .topTrailing) {
                    Button("Hide offer", systemImage: "xmark") { model.offerCardHidden = true }
                        .labelStyle(.iconOnly)
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.muted)
                        .frame(width: Theme.Size.target, height: Theme.Size.target)
                }
            }
        }
    }
}
