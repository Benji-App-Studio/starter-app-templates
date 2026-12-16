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
                    Art("berry-gift", height: 120).breathing()
                        .padding(.top, Theme.Spacing.xl)
                    VStack(spacing: Theme.Spacing.xs) {
                        Text("Congratulations!")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(remaining == nil
                             ? "This offer has run out, but every plan still starts with your full program."
                             : "You have unlocked \(discount)% off! Don't miss this opportunity.")
                            .font(Theme.Typeface.lead)
                            .foregroundStyle(Theme.muted)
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
                .background(Theme.paper)
            }
        }
        .background(Theme.paper.ignoresSafeArea())
        .overlay { Confetti() }
        .overlay(alignment: .topLeading) {
            Button { if let onClose { onClose() } else { model.funnel = .notifications } } label: {
                Image(systemName: "xmark")
                    .font(.title3.weight(.light))
                    .frame(width: Theme.Size.target, height: Theme.Size.target)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .foregroundStyle(Theme.ink)
            .accessibilityLabel("Close")
            .padding(.leading, Theme.Spacing.xs)
        }
        .onAppear { model.startOfferIfNeeded() }
        .noticeAlert($notice)
    }

    /// The card: a sky band with the countdown, a navy price pill sitting on the band's curve, and a
    /// "-75%" sash across the corner.
    private func offerCard(remaining: TimeInterval?) -> some View {
        let offer = store.plan(.offer)
        return VStack(spacing: 0) {
            VStack(spacing: Theme.Spacing.md) {
                Text("Special Offer")
                    .font(Theme.Typeface.displaySmall)
                    .foregroundStyle(Theme.ink)
                if let remaining {
                    OfferCountdown(remaining: remaining)
                }
            }
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.xxl + Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .background(Theme.skyTint, in: ArcBand())
            VStack(spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(offer?.displayPricePerMonth ?? "$0.00")
                        .font(.system(.title, design: .rounded).weight(.bold))
                    Text("/month")
                        .font(Theme.Typeface.callout.weight(.semibold))
                }
                Text(offer.map { "12 months for \($0.displayPrice)" } ?? "12 months")
                    .font(Theme.Typeface.footnote)
                    .opacity(0.75)
            }
            .foregroundStyle(Theme.onButton)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.button, in: .rect(cornerRadius: Theme.Radius.tile))
            .redacted(reason: offer == nil ? .placeholder : [])
            .padding(.top, -(Theme.Spacing.xxl))
            .padding(.bottom, Theme.Spacing.lg)
        }
        .background(Theme.surface)
        .overlay(alignment: .topLeading) { CornerRibbon(text: "-\(discount)%") }
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline))
        .opacity(remaining == nil ? 0.6 : 1)
    }
}
