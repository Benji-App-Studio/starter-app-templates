import SwiftUI

/// The overall rank once placements are done: the big crest, its title and what comes next.
struct OverallRankCard: View {
    let tier: RankTier
    let ranked: Int

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            RankCrest(tier: tier, size: Theme.Size.rankLarge)
                .accessibilityHidden(true)
            Text(tier.title)
                .font(Theme.Typeface.masthead)
                .foregroundStyle(tier.ranksTint)
            Text(nextLine)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.lg)
        .cardBackground(radius: Theme.Radius.hero)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Overall rank \(tier.title). \(nextLine)")
    }

    private var nextLine: String {
        let across = "Across \(Formats.count(ranked, "ranked exercise", "ranked exercises"))."
        guard let next = tier.next else { return "\(across) The top of the ladder." }
        return "\(across) Lift your weakest ones to climb to \(next.title)."
    }
}
