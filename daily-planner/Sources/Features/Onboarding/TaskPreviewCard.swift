import SwiftUI

/// The task being made in onboarding, as it will look on the timeline.
struct TaskPreviewCard: View {
    let draft: TaskDraft

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            TaskIcon(symbol: draft.symbol, color: draft.color.color,
                     height: min(CGFloat(draft.duration) * Theme.Size.pointsPerMinute, 96))
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(TimeText.range(start: draft.startMinute, duration: draft.duration))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.numericText())
                Text(draft.trimmedTitle.isEmpty ? "Your task" : draft.trimmedTitle)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
            }
            Spacer(minLength: 0)
            Circle()
                .strokeBorder(draft.color.color, lineWidth: 2)
                .frame(width: 26, height: 26)
        }
        .card()
        .animation(Motion.fill, value: draft.duration)
        .animation(Motion.quick, value: draft.startMinute)
        .animation(Motion.quick, value: draft.color)
        .accessibilityElement(children: .combine)
    }
}
