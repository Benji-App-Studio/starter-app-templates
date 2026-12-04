import SwiftUI

/// One ranked exercise: its crest, name, tier and best, and a bar toward the next tier.
struct ExerciseRankRow: View {
    let rank: ExerciseRank
    let name: String
    let units: WeightUnit

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            RankCrest(tier: rank.tier)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline) {
                    Text(name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Spacer(minLength: Theme.Spacing.xs)
                    Text(best)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.muted)
                        .monospacedDigit()
                }
                Text(rank.tier.title)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(rank.tier.ranksTint)
                FillBar(value: rank.progress, tint: rank.tier.ranksTint)
            }
        }
        .padding(Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .cardBackground()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name), \(rank.tier.title), best \(best), \(Int((rank.progress * 100).rounded())) percent to the next tier")
    }

    private var best: String {
        if case .reps = RankStandard.of(rank.exerciseID, muscle: rank.muscle) {
            return Formats.count(Int(rank.best), "rep", "reps")
        }
        return "\(Formats.weight(rank.best, units)) est. 1RM"
    }
}
