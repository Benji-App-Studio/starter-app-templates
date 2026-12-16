import SwiftUI

/// The paywall's top: Nimbus and Pip with the flag, the accent title with a short rule under it,
/// a bold line, and the three benefits with ring bullets.
struct PaywallHeader: View {
    /// The ring bullet grows with the benefit text beside it.
    @ScaledMetric(relativeTo: .callout) private var ringBullet = Theme.Size.ringBullet

    var body: some View {
        let bulletLift = ringBullet * 0.15
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Art.paywallHero.image
                .resizable()
                .scaledToFit()
                .frame(maxHeight: Theme.Size.paywallArt)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(PaywallConfig.headline)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.accentInk)
                    .accessibilityAddTraits(.isHeader)
                Capsule()
                    .fill(Theme.accent)
                    .frame(width: Theme.Size.tapTarget * 2, height: Theme.Size.titleRule)
                    .accessibilityHidden(true)
            }
            Text(PaywallConfig.subheadline)
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                ForEach(PaywallConfig.benefits) { benefit in
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                        Circle()
                            .strokeBorder(Theme.accent, lineWidth: 4)
                            .frame(width: ringBullet, height: ringBullet)
                            .alignmentGuide(.firstTextBaseline) { $0[.bottom] - bulletLift }
                            .accessibilityHidden(true)
                        Text(benefit.text)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
