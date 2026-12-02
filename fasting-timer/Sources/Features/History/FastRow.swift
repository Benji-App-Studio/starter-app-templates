import SwiftUI

/// One finished fast: how long, on which plan, when, and whether it reached the goal.
struct FastRow: View {
    let fast: Fast
    let now: Date

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let reached = fast.isGoalReached(at: now)
        let endedAt = fast.endedAt ?? now
        // At accessibility sizes the goal note moves under the details instead of squeezing them.
        let large = dynamicTypeSize.isAccessibilitySize
        let layout = large
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        layout {
            Image(systemName: reached ? "checkmark.circle.fill" : "circle.dashed")
                .font(Theme.Typeface.headline)
                .foregroundStyle(reached ? Theme.gold : Theme.muted)
                .frame(width: Theme.Spacing.xl)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(FastFormat.duration(fast.duration(at: now)))
                        .font(Theme.Typeface.label)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                    Text("\(fast.protocolID) plan")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                Text("\(FastFormat.day(fast.startedAt, now: now)), \(FastFormat.time(fast.startedAt)) to \(FastFormat.time(endedAt))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .lineLimit(large ? nil : 1)
            if !large {
                Spacer(minLength: Theme.Spacing.xs)
            }
            Text(reached ? "Goal" : "\(FastFormat.duration(fast.goalInterval - fast.duration(at: now))) short")
                .font(Theme.Typeface.caption)
                .monospacedDigit()
                .foregroundStyle(reached ? Theme.gold : Theme.muted)
                .lineLimit(1)
        }
        .frame(minHeight: Theme.Size.listRow)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Edit or delete this fast")
    }
}
