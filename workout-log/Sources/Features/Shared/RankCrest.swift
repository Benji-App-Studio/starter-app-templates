import SwiftUI

/// The crest art for a rank tier.
struct RankCrest: View {
    let tier: RankTier
    var size: CGFloat = Theme.Size.rankSmall

    var body: some View {
        Image(tier.asset)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityLabel(tier.title)
    }
}
