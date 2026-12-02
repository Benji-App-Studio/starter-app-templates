import SwiftUI

/// A routine in Home's start table: name, what is in it, when it was last done, and a play cell.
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
                        .lineLimit(1)
                    Text(RoutineMeta.line(routine))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "play.fill")
                    .font(.footnote.weight(.bold))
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
