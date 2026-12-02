import SwiftUI

/// One session in an exercise's log: the day and every checked set, PRs marked.
struct SessionLogRow: View {
    let session: ExerciseSession
    let units: WeightUnit

    private var line: String {
        session.sets
            .map { set in Formats.set(set.weightKg, set.reps, units) + (set.isPR ? " PR" : "") }
            .joined(separator: ", ")
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(Formats.relativeDate(session.startedAt))
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Text(line)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .monospacedDigit()
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
    }
}
