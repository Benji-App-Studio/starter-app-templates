import SwiftUI

/// Two laurel badges with plain facts about the app, where the reference shows awards.
struct ProofRow: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.md) {
                ForEach(PaywallConfig.badges, id: \.text) { badge in
                    HStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: "laurel.leading")
                        VStack(spacing: Theme.Spacing.xxs) {
                            Image(systemName: badge.symbol).font(.footnote)
                            Text(badge.text)
                                .font(Theme.Typeface.label)
                                .multilineTextAlignment(.center)
                        }
                        Image(systemName: "laurel.trailing")
                    }
                    .font(.title)
                    .foregroundStyle(Theme.gold)
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(badge.text)
                }
            }
            Text(PaywallConfig.proofLine)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
        }
    }
}
