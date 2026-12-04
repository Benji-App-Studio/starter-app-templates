import SwiftUI

/// A small card naming a muscle and its rank, with the crest: "Chest · Elite".
struct RankCallout: View {
    let muscle: String
    let tier: RankTier
    let tint: Color

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                Text(muscle)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Text(tier.title.uppercased())
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(tint)
            }
            RankCrest(tier: tier, size: Theme.Size.rankSmall)
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
        .cardBackground(radius: Theme.Radius.table)
        .accessibilityElement(children: .combine)
    }
}
