import SwiftUI

/// A finished workout in History: name, day, length and sets, volume and records on the right.
struct SessionRow: View {
    let workout: Workout
    let units: WeightUnit

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(workout.name)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text("\(Formats.relativeDate(workout.startedAt)), \(Formats.duration(workout.duration)), \(Formats.count(workout.completedSets.count, "set"))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                Text(Formats.volume(workout.volumeKg, units))
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                if workout.recordCount > 0 {
                    Label(Formats.count(workout.recordCount, "PR"), systemImage: "trophy.fill")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.record)
                        .labelStyle(.titleAndIcon)
                } else {
                    Text(units.rawValue)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            .fixedSize()
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
