import SwiftUI

/// A saved set in a finished workout: number, weight × reps, and the PR mark when it was one.
struct LoggedSetRow: View {
    let set: WorkoutSet
    let units: WeightUnit

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(set.setNumber, format: .number)
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Size.setColumn)
            Text(Formats.set(set.weightKg, set.reps, units))
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            if set.isPR {
                RecordBadge()
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.trailing, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .accessibilityElement(children: .combine)
    }
}
