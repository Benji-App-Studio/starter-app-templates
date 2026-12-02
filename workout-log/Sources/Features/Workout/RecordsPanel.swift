import SwiftUI

/// The records a finished workout set, on a table edged in record red.
struct RecordsPanel: View {
    let sets: [WorkoutSet]
    let index: ExerciseIndex
    let units: WeightUnit

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label(sets.count == 1 ? "New record" : "\(sets.count) new records", systemImage: "trophy.fill")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.record)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget, alignment: .leading)
            ForEach(sets) { set in
                TableDivider()
                HStack(spacing: Theme.Spacing.sm) {
                    Text(index.name(set.exerciseID))
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(Formats.set(set.weightKg, set.reps, units))
                        .font(Theme.Typeface.numeralSmall)
                        .foregroundStyle(Theme.record)
                        .lineLimit(1)
                        .fixedSize()
                }
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.row)
                .accessibilityElement(children: .combine)
            }
        }
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.table))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.table)
                .strokeBorder(Theme.record, lineWidth: Theme.Line.hairline)
        }
    }
}
