import SwiftUI

/// A routine in Home's start table: name, what is in it, when it was last done, its planned set
/// blocks, and a play cell.
struct RoutineStartRow: View {
    let routine: Routine
    let isNext: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    if isNext {
                        Text("Up next")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.accent)
                    }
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
                Image(systemName: "play.fill")
                    .font(Theme.Icon.cell)
                    .foregroundStyle(isNext ? Theme.onAccent : Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .background(isNext ? Theme.accent : Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Start \(routine.name)")
        .accessibilityValue(RoutineMeta.line(routine))
    }
}
