import SwiftUI

/// Eight small hexagons, one per tier, that light up one after the other as far as `tier`.
struct TierPips: View {
    let tier: RankTier
    var isLit = true

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs + Theme.Spacing.hair) {
            ForEach(Array(RankTier.allCases.enumerated()), id: \.element) { index, step in
                Image(systemName: "hexagon.fill")
                    .font(Theme.Icon.row)
                    .foregroundStyle(step <= tier && isLit ? tier.ranksTint : Theme.onHero.opacity(Theme.Opacity.tint))
                    .animation(Motion.light(index), value: isLit)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Tier \(tier.rawValue) of \(RankTier.allCases.count)")
    }
}
