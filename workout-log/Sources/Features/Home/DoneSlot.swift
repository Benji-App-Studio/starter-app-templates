import SwiftUI

/// A session done this week: amber number and check on an amber-tinted row, its day, length and
/// volume, and a block per checked set (red for a record).
struct DoneSlot: View {
    let number: Int
    let workout: Workout
    let isBonus: Bool
    let units: WeightUnit

    private var detail: String {
        var parts = [Formats.relativeDate(workout.startedAt), Formats.duration(workout.duration), "\(Formats.volume(workout.volumeKg, units)) \(units.rawValue)"]
        if workout.recordCount > 0 { parts.append(Formats.count(workout.recordCount, "PR")) }
        if isBonus { parts.append("bonus") }
        return parts.joined(separator: ", ")
    }

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Text(number, format: .number)
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.setColumn, height: Theme.Size.tapTarget)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text(workout.name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(2)
                }
                SetBlocks(groups: BlockGroups.session(workout))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "checkmark")
                .font(Theme.Icon.check)
                .foregroundStyle(Theme.onAccent)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.table))
                .accessibilityHidden(true)
        }
        .padding(.leading, Theme.Spacing.xs)
        .padding(.trailing, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.accentTint)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Session \(number), \(workout.name), done")
        .accessibilityValue(detail)
    }
}
