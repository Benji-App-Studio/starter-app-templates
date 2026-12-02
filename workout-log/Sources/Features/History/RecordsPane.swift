import SwiftUI

/// History's records: how many exercises have one, the latest, and every exercise's heaviest set
/// with its top-set trend. With none yet, the exercises from the routines are listed with a dash
/// where each record will go, under one add row.
struct RecordsPane: View {
    let records: [ExerciseRecord]
    let trends: [String: [Double]]
    /// Exercises in the routines, in routine order, for the empty pane.
    let planned: [ExerciseInfo]
    let index: ExerciseIndex
    let units: WeightUnit
    let onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HeroNumber(value: "\(records.count)", unit: records.count == 1 ? "record" : "records", caption: caption)
        }
        .padding(.horizontal, Theme.Spacing.gutter)

        if records.isEmpty {
            Section {
                VStack(spacing: Theme.Spacing.sm) {
                    AddRow(title: "Set your first records", detail: "Finish a workout with weights and each exercise's heaviest set lands here", systemImage: "play.fill", action: onStart)
                    if !planned.isEmpty {
                        TablePanel {
                            ForEach(planned.enumerated(), id: \.element.id) { offset, info in
                                if offset > 0 { TableDivider() }
                                PlannedRecordRow(info: info)
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            } header: {
                TableSectionHeader(title: planned.isEmpty ? "Heaviest sets" : "In your routines")
            }
        } else {
            Section {
                TablePanel {
                    ForEach(records.enumerated(), id: \.element.id) { offset, record in
                        if offset > 0 { TableDivider() }
                        NavigationLink(value: ExerciseRoute(exerciseID: record.exerciseID)) {
                            RecordRow(record: record, name: index.name(record.exerciseID), units: units, trend: trends[record.exerciseID] ?? [])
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

    private var caption: String {
        guard let latest = records.first else {
            return planned.isEmpty ? "None yet" : "\(Formats.count(planned.count, "exercise")) in your routines to set"
        }
        return "Latest: \(index.name(latest.exerciseID)) \(Formats.weight(latest.bestWeightKg, units)) × \(latest.bestReps), \(Formats.relativeDate(latest.achievedAt).lowercasedFirst)"
    }
}
