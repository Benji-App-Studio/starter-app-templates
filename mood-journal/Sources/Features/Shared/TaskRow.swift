import SwiftUI

/// One routine task: icon, category caption, title, and its state (done, skipped, or how many
/// times are left).
struct TaskRow: View {
    let entry: RoutineEntry

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: entry.isDone ? "checkmark" : entry.task.symbol)
                .font(.system(.callout, weight: .semibold))
                .foregroundStyle(entry.isDone ? Theme.onAccent : tint.ink)
                .frame(width: Theme.Size.icon, height: Theme.Size.icon)
                .background(entry.isDone ? Theme.success : tint.fill, in: .circle)
                .contentTransition(.symbolEffect(.replace))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(entry.task.category):")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text(entry.task.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(entry.isSettled ? Theme.secondary : Theme.ink)
                    .strikethrough(entry.isDone)
            }
            Spacer(minLength: Theme.Spacing.xs)
            if entry.skipped {
                Text("Skipped")
                    .font(Theme.Typeface.tiny)
                    .foregroundStyle(Theme.secondary)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.fill, in: .capsule)
            } else if entry.task.timesPerDay > 1 {
                Text("\(entry.done)/\(entry.task.timesPerDay)")
                    .font(Theme.Typeface.captionBold)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }
            Image(systemName: "chevron.right")
                .font(.system(.footnote, weight: .semibold))
                .foregroundStyle(Theme.hairline)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
        .animation(Motion.quick, value: entry.isDone)
        .accessibilityElement(children: .combine)
        .accessibilityValue(entry.isDone ? "Done" : entry.skipped ? "Skipped" : "\(entry.task.timesPerDay - entry.done) left")
    }

    private var tint: (fill: Color, ink: Color) {
        switch entry.task.action {
        case .mood: (Theme.Tint.sun, Theme.Tint.sunInk)
        case .gratitude: (Theme.Tint.rose, Theme.Tint.roseInk)
        case .anxiety, .breathing: (Theme.Tint.sky, Theme.Tint.skyInk)
        case .worry, .check: (Theme.Tint.sage, Theme.Tint.sageInk)
        case .test: (Theme.plumTint, Theme.plum)
        }
    }
}
