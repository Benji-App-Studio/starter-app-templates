import SwiftUI

/// One routine task: a tinted icon tile, category caption, title, and its state. Done rows turn
/// grey with a struck title and a trailing check box; skipped rows show a "Skipped" tag; future
/// rows are greyed and show no chevron.
struct TaskRow: View {
    let entry: RoutineEntry
    var isFuture = false

    var body: some View {
        let quiet = entry.isSettled || isFuture
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: entry.task.symbol)
                .font(.system(.callout, weight: .semibold))
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundStyle(quiet ? Theme.secondary : tint.ink)
                .frame(width: Theme.Size.taskIcon, height: Theme.Size.taskIcon)
                .background(quiet ? Theme.fill : tint.fill, in: .rect(cornerRadius: Theme.Radius.small - 3))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(entry.task.category):")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text(entry.task.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(quiet ? Theme.secondary : Theme.ink)
                    .strikethrough(entry.isDone, color: Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: Theme.Spacing.xs)
            trailing
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.taskRow)
        .background(entry.isDone || isFuture ? Theme.card.opacity(0.5) : Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
        .zoomSource(ActivitySheet.row(entry.task))
        .animation(Motion.melt, value: entry.isDone)
        .accessibilityElement(children: .combine)
        .accessibilityValue(entry.isDone ? "Done" : entry.skipped ? "Skipped" : isFuture ? "Planned" : "\(entry.task.timesPerDay - entry.done) left")
    }

    @ViewBuilder private var trailing: some View {
        if entry.isDone {
            Image(systemName: "checkmark")
                .font(.system(.footnote, weight: .bold))
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                .background(Theme.hairline, in: .rect(cornerRadius: Theme.Radius.small - 4))
                .transition(MeltTransition())
        } else if entry.skipped {
            Text("Skipped")
                .font(Theme.Typeface.captionBold)
                .foregroundStyle(Theme.ink.opacity(0.8))
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs - 1)
                .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.small - 2))
        } else if !isFuture {
            if entry.task.timesPerDay > 1 {
                Text("\(entry.done)/\(entry.task.timesPerDay)")
                    .font(Theme.Typeface.captionBold)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }
            Image(systemName: "chevron.right")
                .font(.system(.footnote, weight: .semibold))
                .foregroundStyle(Theme.secondary.opacity(0.5))
        }
    }

    private var tint: (fill: Color, ink: Color) { entry.task.action.tint }
}
