import SwiftUI

struct PaywallHeader: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Art.paywallHero.image
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.hero, maxHeight: Theme.Size.exploreCard)
            VStack(spacing: Theme.Spacing.xs) {
                Text(PaywallConfig.headline)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text(PaywallConfig.subheadline)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(PaywallConfig.benefits) { benefit in
                    Label {
                        Text(benefit.text).foregroundStyle(Theme.ink)
                    } icon: {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.mint)
                    }
                    .font(Theme.Typeface.label)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
