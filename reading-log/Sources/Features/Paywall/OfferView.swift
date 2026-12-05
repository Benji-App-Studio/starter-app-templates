import SwiftUI

/// The one-time offer, shown once when the paywall is closed: the yearly plan at a lower price.
/// The saving is worked out from the two real prices. Closing it ends the offer for good.
struct OfferView: View {
    let onClose: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var notice: Notice?
    @State private var entered = false

    private var offer: Plan? { store.plan(.offer) }
    private var yearly: Plan? { store.plan(.yearly) }
    private var savings: Int { offer?.percentOff(comparedTo: yearly) ?? 0 }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Text(PaywallConfig.offerTitle)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)

                VStack(spacing: Theme.Spacing.xs) {
                    Mascot(pose: .gift, size: Theme.Size.smallArt)
                    Text("\(savings)% OFF FOREVER")
                        .font(Theme.Typeface.bigNumber)
                        .foregroundStyle(Theme.onAccent)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.6)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity)
                .padding(Theme.Spacing.xl)
                .background(
                    LinearGradient(
                        colors: [Theme.accent.color(in: palette), Theme.gold.color(in: palette)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    in: .rect(cornerRadius: Theme.Radius.card)
                )
                .overlay(alignment: .topTrailing) { sparkle.padding(Theme.Spacing.md) }
                .overlay(alignment: .bottomLeading) { sparkle.padding(Theme.Spacing.md) }
                .scaleEffect(entered || reduceMotion ? 1 : 0.94)
                .opacity(entered ? 1 : 0)

                if let offer, let yearly {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text(yearly.displayPrice)
                            .strikethrough()
                            .foregroundStyle(Theme.muted)
                        Text("\(offer.displayPrice)/year")
                            .foregroundStyle(Theme.ink)
                    }
                    .font(Theme.Typeface.title2)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(offer.displayPrice) a year instead of \(yearly.displayPrice)")
                }

                Label(PaywallConfig.offerWarning, systemImage: "exclamationmark.triangle.fill")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .padding(Theme.Spacing.sm)
                    .frame(maxWidth: .infinity)
                    .background(Theme.goldSoft, in: .rect(cornerRadius: Theme.Radius.row))

                if let offer {
                    HStack(spacing: Theme.Spacing.sm) {
                        CheckMark(isOn: true)
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text(offer.title)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            if let perMonth = offer.displayPricePerMonth {
                                Text("\(perMonth)/month")
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.muted)
                            }
                        }
                        Spacer(minLength: Theme.Spacing.xs)
                        Text(offer.displayPrice)
                            .font(Theme.Typeface.stat)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                    }
                    .padding(Theme.Spacing.md)
                    .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.row))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.row)
                            .strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected)
                    }
                    .overlay(alignment: .topTrailing) {
                        Text("\(savings)% OFF")
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(Theme.onGold)
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Theme.gold, in: .capsule)
                            .offset(x: -Theme.Spacing.md, y: -Theme.Spacing.sm)
                    }
                    .accessibilityElement(children: .combine)
                } else if store.plansFailed && !store.isLoadingPlans {
                    PlansUnavailable { Task { await store.loadPlans() } }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                CloseButton(action: onClose)
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .background(Theme.background.ignoresSafeArea(edges: .top))
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Continue", isLoading: store.isWorking, isEnabled: offer != nil, action: claim)
                Text("No commitment - cancel anytime.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                PaywallLinks(notice: $notice)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.background)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .background(Theme.background.ignoresSafeArea())
        .noticeAlert($notice)
        .dynamicTypeSize(...Theme.typeLimit)
        .onAppear {
            model.offerUsed = true
            withAnimation(Motion.screen) { entered = true }
        }
    }

    private var sparkle: some View {
        Image(systemName: "sparkles")
            .font(.title2)
            .foregroundStyle(Theme.onAccent.opacity(0.8))
            .accessibilityHidden(true)
    }

    private func claim() {
        Task {
            if let message = await store.purchase(.offer) {
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }
}
