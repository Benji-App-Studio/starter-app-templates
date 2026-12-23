import SwiftUI

/// The task being made in onboarding, as a floating card: its icon in a circle, the time above
/// the title, and an empty ring on the right.
struct TaskPreviewCard: View {
    let draft: TaskDraft

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: draft.symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: 44, height: 44)
                .background(draft.color.color, in: .circle)
                .contentTransition(.symbolEffect(.replace))
            VStack(alignment: .leading, spacing: 2) {
                Text(TimeText.range(start: draft.startMinute, duration: draft.duration))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.numericText())
                Text(draft.trimmedTitle.isEmpty ? "Your task" : draft.trimmedTitle)
                    .font(Theme.Typeface.body.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
            Circle()
                .strokeBorder(draft.color.color.opacity(0.6), lineWidth: 2)
                .frame(width: 24, height: 24)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .shadow(color: .black.opacity(0.07), radius: 14, y: 6)
        .animation(Motion.quick, value: draft.startMinute)
        .animation(Motion.fill, value: draft.duration)
        .animation(Motion.quick, value: draft.color)
        .accessibilityElement(children: .combine)
    }
}
