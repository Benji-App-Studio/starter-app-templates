import SwiftUI

/// A routine in the Routines table, with its planned set blocks; tapping it opens the editor.
struct RoutineRow: View {
    let routine: Routine

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(routine.name)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                Text(RoutineMeta.line(routine))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(2)
                SetBlocks(groups: BlockGroups.planned(routine))
                    .padding(.top, Theme.Spacing.xxs)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text("Edit")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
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
        .accessibilityHint("Opens the routine editor")
    }
}
