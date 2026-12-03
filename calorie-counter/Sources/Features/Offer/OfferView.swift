import SwiftUI

/// "Congratulations!": the yearly plan at the wheel's price, with a 10-minute countdown. Closing it
/// moves on to the app; the same offer stays on the Journal until the timer runs out.
struct OfferView: View {
    /// Set when shown from the Journal card; closing then dismisses instead of moving the funnel.
    var onClose: (() -> Void)?
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var notice: Notice?

    private var discount: Int { OfferMath.discountPercent(store: store) }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let remaining = model.offerRemaining(at: timeline.date)
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    Art("berry-gift", height: 180).breathing()
                        .padding(.top, Theme.Spacing.lg)
                    VStack(spacing: Theme.Spacing.xs) {
                        Text("Congratulations!")
                            .font(Theme.Typeface.hero)
                            .foregroundStyle(Theme.ink)
                        Text(remaining == nil
                             ? "This offer has run out, but every plan still starts with your full program."
                             : "You unlocked \(discount)% off your first year.")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.body)
                            .multilineTextAlignment(.center)
                    }
                    offerCard(remaining: remaining)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: Theme.Spacing.sm) {
                    Button(remaining == nil ? "See all plans" : "Continue") {
                        if remaining == nil {
                            if let onClose { onClose() } else { model.funnel = .paywall }
                        } else {
                            Task { notice = await store.purchase(.offer).map { Notice(title: "Purchase failed", message: $0) } }
                        }
                    }
                    .buttonStyle(.primary)
                    .disabled(store.isWorking)
                    PaywallLinks(notice: $notice)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.lilac)
            }
        }
        .background(Theme.lilac.ignoresSafeArea())
        .overlay(alignment: .topTrailing) {
            Button { if let onClose { onClose() } else { model.funnel = .notifications } } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .frame(width: Theme.Size.target, height: Theme.Size.target)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .foregroundStyle(Theme.muted)
            .accessibilityLabel("Close")
            .padding(.trailing, Theme.Spacing.xs)
        }
        .onAppear { model.startOfferIfNeeded() }
        .noticeAlert($notice)
    }

    private func offerCard(remaining: TimeInterval?) -> some View {
        let offer = store.plan(.offer)
        let yearly = store.plan(.yearly)
        return VStack(spacing: Theme.Spacing.md) {
            Text("Special Offer")
                .font(Theme.Typeface.lead.weight(.bold))
                .foregroundStyle(Theme.ink)
            if let remaining {
                OfferCountdown(remaining: remaining)
            }
            VStack(spacing: Theme.Spacing.xxs) {
                if let yearly {
                    Text(yearly.displayPrice)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .strikethrough()
                        .accessibilityLabel("Was \(yearly.displayPrice)")
                }
                Text(offer.map { "\($0.displayPricePerMonth) / month" } ?? " ")
                    .font(Theme.Typeface.number)
                    .foregroundStyle(Theme.ink)
                Text(offer.map { "12 months for \($0.displayPrice)" } ?? " ")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.body)
            }
            .redacted(reason: offer == nil ? .placeholder : [])
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.field))
        }
        .padding(Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xs)
        .background(Theme.peach, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay(alignment: .topTrailing) {
            Text("-\(discount)%")
                .font(Theme.Typeface.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xxs)
                .background(Theme.accent, in: .capsule)
                .offset(x: -Theme.Spacing.sm, y: -Theme.Spacing.sm)
        }
        .opacity(remaining == nil ? 0.6 : 1)
    }
}
