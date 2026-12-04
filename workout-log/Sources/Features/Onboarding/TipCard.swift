import SwiftUI

/// Kip's advice in a quote card, signed by Kip so it never reads as a customer review.
struct TipCard: View {
    let tip: OnboardingTip

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                Mascot(pose: .face, size: Theme.Size.headerAvatar)
                    .background(Theme.raised, in: .circle)
                Text(tip.source)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Image(systemName: "quote.closing")
                    .font(Theme.Icon.large)
                    .foregroundStyle(Theme.accent)
                    .accessibilityHidden(true)
            }
            Text(tip.quote)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Theme.Spacing.md)
        .cardBackground(radius: Theme.Radius.hero)
        .accessibilityElement(children: .combine)
    }
}
