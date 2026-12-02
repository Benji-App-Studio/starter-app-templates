import SwiftUI

/// An exercise's record in History: name, estimated max and sessions, the weight in record red.
struct RecordRow: View {
    let record: ExerciseRecord
    let name: String
    let units: WeightUnit

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            AdaptiveRow {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text("Est. 1RM \(Formats.weight(record.oneRepMaxKg, units)), \(Formats.count(record.sessions, "session"))")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } trailing: {
                VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                    Text(Formats.weight(record.bestWeightKg, units))
                        .font(Theme.Typeface.numeralSmall)
                        .foregroundStyle(Theme.record)
                        .lineLimit(1)
                    Text("× \(record.bestReps)")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .fixedSize()
            }
            Image(systemName: "chevron.right")
                .font(Theme.Icon.chevron)
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
