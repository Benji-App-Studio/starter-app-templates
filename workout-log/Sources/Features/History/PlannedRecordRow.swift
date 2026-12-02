import SwiftUI

/// An exercise from the routines that has no record yet: its name and muscle with a dash where the
/// heaviest set will go, so empty Records still shows what is coming.
struct PlannedRecordRow: View {
    let info: ExerciseInfo

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(info.name)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                Text("\(info.muscle.rawValue), no record yet")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text("–")
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .accessibilityElement(children: .combine)
    }
}
