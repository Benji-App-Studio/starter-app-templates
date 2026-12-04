import SwiftUI

/// The one-time offer: the saving, the monthly price, the yearly total and a countdown. The
/// countdown also shows on the reward card on Today until it runs out.
struct OfferView: View {
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var notice: Notice?

    private var offer: Plan? { store.plan(.offer) }
    private var savings: Int? { offer?.percentOff(comparedTo: store.plan(.oneMonth)) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Mascot(pose: .gift, size: Theme.Size.stepArt)
                Text("Our exclusive offer")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: Theme.Spacing.sm) {
                    Text("\(savings ?? 0)% OFF")
                        .font(Theme.Typeface.bigNumber)
                        .foregroundStyle(Theme.onApricot)
                    Text("for your first year")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.onApricot)
                }
                .frame(maxWidth: .infinity)
                .padding(Theme.Spacing.lg)
                .background(Theme.apricot, in: .rect(cornerRadius: Theme.Radius.card))
                if let offer {
                    VStack(spacing: Theme.Spacing.xs) {
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                            Text(offer.displayPricePerMonth).font(Theme.Typeface.stat)
                            Text("/ month").font(Theme.Typeface.callout).foregroundStyle(Theme.muted)
                        }
                        Text("\(offer.title) for \(offer.displayPrice)")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity)
                    .card(padding: Theme.Spacing.lg)
                }
                if let deadline = model.offerDeadline {
                    OfferCountdown(deadline: deadline)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack { CloseButton(action: onClose); Spacer() }
                .padding(.horizontal, Theme.Spacing.xs)
                .background(Theme.background.ignoresSafeArea(edges: .top))
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(title: "Claim offer", isLoading: store.isWorking, isEnabled: offer != nil, action: claim)
                Text(offer.map { "\($0.billingLine). Cancel anytime." } ?? " ")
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
        .onAppear {
            if model.offerDeadline == nil {
                model.offerDeadline = .now.addingTimeInterval(PaywallConfig.offerHours * 3600)
            }
        }
    }

    private func claim() {
        Task {
            if let message = await store.purchase(.offer) {
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }
}
