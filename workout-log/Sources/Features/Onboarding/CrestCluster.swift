import SwiftUI

/// The rank crests scattered in three rows, the highest in the middle.
struct CrestCluster: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack(alignment: .center, spacing: Theme.Spacing.lg) {
                RankCrest(tier: .silver, size: Theme.Size.crest)
                RankCrest(tier: .legend, size: Theme.Size.rankLarge)
                RankCrest(tier: .gold, size: Theme.Size.crest)
            }
            HStack(spacing: Theme.Spacing.lg) {
                RankCrest(tier: .bronze, size: Theme.Size.crest)
                RankCrest(tier: .diamond, size: Theme.Size.crestLarge)
                RankCrest(tier: .platinum, size: Theme.Size.crest)
            }
            HStack(spacing: Theme.Spacing.xl) {
                RankCrest(tier: .stone, size: Theme.Size.crestSmall)
                RankCrest(tier: .elite, size: Theme.Size.crest)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rank crests from \(RankTier.stone.title) to \(RankTier.legend.title)")
    }
}
