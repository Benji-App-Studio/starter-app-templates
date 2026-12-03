import SwiftUI

/// The outlined card with the offer title and the price, the regular price struck beside it.
struct PriceCard: View {
    let plan: Plan?
    let isLoading: Bool
    let failed: Bool
    let retry: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(PaywallConfig.priceTitle)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
            if let plan {
                HStack(spacing: Theme.Spacing.xs) {
                    Text(plan.displayPrice)
                        .font(Theme.Typeface.headline.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                    if let anchor = PaywallConfig.compareAtPrice, anchor > plan.price {
                        Text(anchor, format: .currency(code: plan.currencyCode))
                            .font(Theme.Typeface.callout.monospacedDigit())
                            .strikethrough()
                            .foregroundStyle(Theme.secondary)
                            .accessibilityLabel(Text("Regular price \(anchor.formatted(.currency(code: plan.currencyCode)))"))
                    }
                }
                Text(plan.isLifetime ? "One-time payment" : "per \(plan.period)")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.secondary)
            } else if failed && !isLoading {
                Button("Prices didn't load. Try again", action: retry)
                    .font(Theme.Typeface.callout)
                    .frame(minHeight: Theme.Size.hit)
            } else {
                Text("$00.00")
                    .font(Theme.Typeface.headline)
                    .redacted(reason: .placeholder)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected)
        }
        .accessibilityElement(children: .combine)
    }
}
