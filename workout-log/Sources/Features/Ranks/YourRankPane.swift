import SwiftUI

/// Your rank: placements until ten exercises are ranked, then the overall crest; every ranked
/// exercise, strongest first; and the rank over time.
struct YourRankPane: View {
    let ranks: [String: ExerciseRank]
    let index: ExerciseIndex
    let units: WeightUnit
    let history: [RankHistoryPoint]
    let onRankExercises: () -> Void

    var body: some View {
        let sorted = ranks.values.sorted { ($0.tier, $0.progress) > ($1.tier, $1.progress) }
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            if ranks.count >= RankMath.placementCount, let overall = RankMath.overall(ranks) {
                OverallRankCard(tier: overall, ranked: ranks.count)
            } else {
                PlacementsCard(ranked: ranks.count, onRank: onRankExercises)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Exercise ranks")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                if sorted.isEmpty {
                    EmptyState(
                        mark: .plates,
                        title: "Nothing ranked yet",
                        message: "Log a set of any exercise and it gets a tier, from Stone all the way to Legend.",
                        actionTitle: "Start a workout",
                        action: onRankExercises
                    )
                    .padding(Theme.Spacing.md)
                    .cardBackground()
                } else {
                    ForEach(sorted) { rank in
                        ExerciseRankRow(rank: rank, name: index.name(rank.exerciseID), units: units)
                    }
                }
            }
            RankHistoryChart(points: history)
        }
    }
}
