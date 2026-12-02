import SwiftUI

/// History's records: how many exercises have one, the latest, and every exercise's heaviest set.
struct RecordsPane: View {
    let records: [ExerciseRecord]
    let index: ExerciseIndex
    let units: WeightUnit
    let onStart: () -> Void

    var body: some View {
        if records.isEmpty {
            EmptyState(
                mark: .plates,
                title: "No records yet",
                message: "Your heaviest set of every exercise lands here. Finish a workout with weights to start.",
                actionTitle: "Start a workout",
                action: onStart
            )
            .padding(.horizontal, Theme.Spacing.gutter)
        } else {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HeroNumber(value: "\(records.count)", unit: records.count == 1 ? "record" : "records", caption: latestLine)
            }
            .padding(.horizontal, Theme.Spacing.gutter)

            Section {
                TablePanel {
                    ForEach(records.enumerated(), id: \.element.id) { offset, record in
                        if offset > 0 { TableDivider() }
                        NavigationLink(value: ExerciseRoute(exerciseID: record.exerciseID)) {
                            RecordRow(record: record, name: index.name(record.exerciseID), units: units)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            } header: {
                TableSectionHeader(title: "Heaviest sets")
            }
        }
    }

    private var latestLine: String {
        guard let latest = records.first else { return "" }
        return "Latest: \(index.name(latest.exerciseID)) \(Formats.weight(latest.bestWeightKg, units)) × \(latest.bestReps), \(Formats.relativeDate(latest.achievedAt).lowercasedFirst)"
    }
}
