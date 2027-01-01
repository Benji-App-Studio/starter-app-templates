import SwiftUI

/// The yearly plan at the welcome price, shown once. There is no clock: the price stays in the plan list.
struct OfferPage: View {
    let onClose: () -> Void
    @Environment(PurchaseStore.self) private var store
    @State private var notice: Notice?

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                QuizTitle(title: "A welcome from Berry", detail: "A year of Premium for less. Take your time: this price stays in your plan list.")
                if let offer = store.plan(.offer) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                            Text(offer.displayPrice).font(Theme.Typeface.bigNumber).foregroundStyle(Theme.ink)
                            if let yearly = store.plan(.yearly) {
                                Text(yearly.displayPrice)
                                    .font(Theme.Typeface.lead.monospacedDigit())
                                    .strikethrough()
                                    .foregroundStyle(Theme.muted)
                                    .accessibilityLabel("instead of \(yearly.displayPrice)")
                            }
                        }
                        Text("a \(offer.period), that is \(offer.displayPricePerMonth) a month")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.body)
                    }
                    .card(padding: Theme.Spacing.lg)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footBar {
            if let offer = store.plan(.offer) {
                Text(offer.terms)
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.body)
                    .multilineTextAlignment(.center)
            }
            Button(store.isPurchasing ? "One moment…" : "Get Premium") { Task { notice = await store.purchase(.offer) } }
                .buttonStyle(.primary)
                .disabled(store.isWorking || store.plan(.offer) == nil)
            Button("No, thank you", action: onClose)
                .font(Theme.Typeface.calloutStrong)
                .foregroundStyle(Theme.ink)
                .frame(minHeight: Theme.Size.target)
                .disabled(store.isWorking)
            LegalLine()
        }
        .noticeAlert($notice)
    }
}
