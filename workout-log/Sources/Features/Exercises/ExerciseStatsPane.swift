import SwiftUI

/// The exercise in numbers: heaviest set in record red, estimated max, sessions and sets, and the
/// top set of each session as a line.
struct ExerciseStatsPane: View {
    let sessions: [ExerciseSession]
    let units: WeightUnit

    private static let chartSessions = 12

    var body: some View {
        let weighted = sessions.flatMap(\.sets).filter { $0.weightKg != nil && ($0.reps ?? 0) > 0 }
        let best = weighted.max { ($0.weightKg ?? 0) < ($1.weightKg ?? 0) }
        let oneRepMax = weighted.map { RecordMath.oneRepMax(weightKg: $0.weightKg ?? 0, reps: $0.reps ?? 0) }.max() ?? 0
        let totalSets = sessions.reduce(0) { $0 + $1.sets.count }
        let chart = Array(sessions.reversed().suffix(Self.chartSessions))

        if sessions.isEmpty {
            EmptyState(mark: .plates, title: "No sets yet", message: "Log this exercise in a workout and its best set, estimated max and every session show up here.")
        } else {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HeroNumber(
                    value: best.map { Formats.weightValue($0.weightKg ?? 0, units) } ?? "–",
                    unit: units.rawValue,
                    caption: best.map { "Heaviest set, \(Formats.count($0.reps ?? 0, "rep"))" } ?? "No weighted sets",
                    tint: Theme.record
                )
                .padding(Theme.Spacing.md)
                .cardBackground()
                HStack(spacing: Theme.Spacing.xs) {
                    StatCell(label: "Est. 1RM", value: oneRepMax > 0 ? Formats.weightValue(oneRepMax, units) : "–", unit: oneRepMax > 0 ? units.rawValue : nil)
                        .cardBackground()
                    StatCell(label: "Sessions", value: "\(sessions.count)")
                        .cardBackground()
                    StatCell(label: "Sets", value: "\(totalSets)")
                        .cardBackground()
                }
                if chart.count > 1 {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Top set per session, \(units.rawValue)")
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.ink)
                        TopSetChart(sessions: chart, units: units)
                    }
                    .padding(Theme.Spacing.md)
                    .cardBackground()
                }
                Text("Weights in \(units.rawValue). Est. 1RM uses the Epley formula.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
    }
}
