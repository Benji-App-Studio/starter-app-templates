import SwiftUI

/// A finished workout in History: name, day, length and sets, a block per checked set (amber this
/// week, steel before, red for a record), volume and records on the right.
struct SessionRow: View {
    let workout: Workout
    let units: WeightUnit

    var body: some View {
        AdaptiveRow {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(workout.name)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                Text("\(Formats.relativeDate(workout.startedAt)), \(Formats.duration(workout.duration)), \(Formats.count(workout.completedSets.count, "set"))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(2)
                SetBlocks(groups: BlockGroups.session(workout))
                    .padding(.top, Theme.Spacing.xxs)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } trailing: {
            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                Text(Formats.volume(workout.volumeKg, units))
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                if workout.recordCount > 0 {
                    Label("\(units.rawValue) · \(Formats.count(workout.recordCount, "PR"))", systemImage: "trophy.fill")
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
