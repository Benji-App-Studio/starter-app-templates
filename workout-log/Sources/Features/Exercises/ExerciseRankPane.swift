import SwiftUI

/// The exercise's rank: the current crest and how far to the next, then the eight-tier ladder from
/// Legend down to Stone with what each one takes at your body weight.
struct ExerciseRankPane: View {
    let info: ExerciseInfo
    let rank: ExerciseRank?
    let bodyweightKg: Double
    let units: WeightUnit

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            summary
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity)
                .cardBackground()

            VStack(spacing: Theme.Spacing.xxs) {
                ForEach(RankTier.allCases.reversed()) { tier in
                    RankLadderRow(
                        tier: tier,
                        requirement: requirement(for: tier),
                        isCurrent: rank?.tier == tier,
                        isReached: rank.map { tier < $0.tier } ?? false
                    )
                }
            }
            .padding(Theme.Spacing.xs)
            .cardBackground()

            Text(footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private var summary: some View {
        VStack(spacing: Theme.Spacing.sm) {
            RankCrest(tier: rank?.tier ?? .stone, size: Theme.Size.rankLarge)
                .opacity(rank == nil ? Theme.Opacity.disabled : 1)
            if let rank {
                Text(rank.tier.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                if let next = rank.tier.next {
                    FillBar(value: rank.progress, tint: Theme.select)
                    Text("Next: \(next.title), \(requirement(for: next).lowercased())")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                        .monospacedDigit()
                } else {
                    Text("The top of the ladder. Keep it there.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            } else {
                Text("Log this exercise to get a rank!")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Text("One checked set is enough to place you on the ladder.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var footnote: String {
        switch RankStandard.of(info.id, muscle: info.muscle) {
        case .load:
            "Loads are estimated one-rep maxes (Epley) at your body weight of \(Formats.weight(bodyweightKg, units)). Log a weigh-in to keep them current."
        case .reps:
            "Body-weight move: ranked by your best set of reps."
        }
    }

    private func requirement(for tier: RankTier) -> String {
        guard tier.threshold > 0 else { return "Any logged set" }
        switch RankStandard.of(info.id, muscle: info.muscle) {
        case .load:
            let kg = RankMath.loadNeeded(for: tier, exerciseID: info.id, muscle: info.muscle, bodyweightKg: bodyweightKg) ?? 0
            return "Est. 1RM \(Formats.weight(kg, units))"
        case .reps(let target):
            let reps = Int((tier.threshold * Double(target)).rounded(.up))
            return "\(Formats.count(reps, "rep")) in one set"
        }
    }
}
