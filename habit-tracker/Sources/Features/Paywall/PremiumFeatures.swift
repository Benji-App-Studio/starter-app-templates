import SwiftUI

/// The "Premium Features" card: each Pro feature with a coloured round icon and a check.
struct PremiumFeatures: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Premium Features")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            ForEach(Array(PaywallConfig.benefits.enumerated()), id: \.element.id) { index, benefit in
                let color = HabitColor.allCases[index % HabitColor.allCases.count]
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: benefit.symbol)
                        .font(Theme.Typeface.captionStrong)
                        .foregroundStyle(color.solid)
                        .frame(width: Theme.Size.cardButton - Theme.Spacing.xs, height: Theme.Size.cardButton - Theme.Spacing.xs)
                        .background(color.tint, in: .circle)
                        .accessibilityHidden(true)
                    Text(benefit.text)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: 0)
                    Image(systemName: "checkmark")
                        .font(Theme.Typeface.captionStrong)
                        .foregroundStyle(Theme.accent)
                        .accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .card()
    }
}
