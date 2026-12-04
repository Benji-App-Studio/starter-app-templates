import SwiftUI

/// One muscle group: its crest (or an empty hexagon), the tier, how many of its exercises are
/// ranked, and a bar of that share.
struct MuscleRankRow: View {
    let rank: MuscleRank

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Group {
                if let tier = rank.tier {
                    RankCrest(tier: tier, size: Theme.Size.ranksMuscleCrest)
                } else {
                    Image(systemName: "hexagon")
                        .font(Theme.Icon.large)
                        .foregroundStyle(Theme.chartQuiet)
                        .frame(width: Theme.Size.ranksMuscleCrest, height: Theme.Size.ranksMuscleCrest)
                }
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline) {
                    Text(rank.muscle.rawValue)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: Theme.Spacing.xs)
                    Text(rank.tier?.title ?? "Unranked")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(rank.tier?.ranksTint ?? Theme.muted)
                }
                Text("\(rank.ranked)/\(rank.total) ranked")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText())
                FillBar(value: rank.total > 0 ? Double(rank.ranked) / Double(rank.total) : 0,
                        tint: rank.tier?.ranksTint ?? Theme.chartQuiet)
            }
        }
        .padding(Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .cardBackground()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(rank.muscle.rawValue), \(rank.tier?.title ?? "unranked"), \(rank.ranked) of \(rank.total) exercises ranked")
    }
}
