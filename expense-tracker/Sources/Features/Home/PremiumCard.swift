import SwiftUI

/// The upsell at the top of Home for free users: watercolour wash, heart, price and Get Now.
struct PremiumCard: View {
    @Environment(PurchaseStore.self) private var store
    let open: () -> Void

    private var price: String? {
        (store.plans.first { $0.id == PaywallConfig.defaultPlan } ?? store.plans.first)?.displayPrice
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(decorative: "Heart")
                .resizable()
                .scaledToFit()
                .frame(height: 64)
                .accessibilityHidden(true)
            Text("\(AppConfig.name) Premium".uppercased())
                .font(Theme.Typeface.caption)
                .tracking(Theme.tracking)
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xxs)
                .background(Theme.accent, in: .capsule)
            Text(PaywallConfig.headline)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            if let price {
                Text("For just \(price)")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
            }
            Text("One-time payment. No subscription!")
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.secondary)
            Button("Get now", action: open)
                .buttonStyle(.outlineFilled)
                .padding(.top, Theme.Spacing.xxs)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.md)
        .background(alignment: .topTrailing) {
            Image(decorative: "Wash")
                .resizable()
                .scaledToFit()
                .scaleEffect(x: -1)
                .foregroundStyle(Theme.accent.opacity(0.3))
                .frame(width: 220)
                .offset(x: 28, y: -12)
                .accessibilityHidden(true)
        }
        .background(Theme.card)
        .clipShape(.rect(cornerRadius: Theme.Radius.card, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .strokeBorder(Theme.accent.opacity(0.3), lineWidth: Theme.Stroke.hairline)
        }
    }
}
