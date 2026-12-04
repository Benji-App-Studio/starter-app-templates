import SwiftUI

/// The rank card under the body map on page one: the user's avatar and name with the first crest
/// they can earn, so the offer reads as "this could be you".
struct RankPreviewCard: View {
    let name: String
    let avatarAsset: String
    var tier: RankTier = .bronze

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(avatarAsset)
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.paywallRankAvatar, height: Theme.Size.paywallRankAvatar)
                .clipShape(.circle)
                .overlay { Circle().strokeBorder(Theme.gold, lineWidth: Theme.Size.selectBorder) }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                Text(name)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text(tier.title.uppercased())
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.gold)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            RankCrest(tier: tier, size: Theme.Size.paywallRankAvatar)
        }
        .padding(Theme.Spacing.md)
        .cardBackground(radius: Theme.Radius.hero)
        .accessibilityElement(children: .combine)
    }
}
