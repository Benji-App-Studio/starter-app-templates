import SwiftUI

/// Today's check-off on the habit screen: the same hold as the Today board, as one wide key.
struct HoldCard: View {
    let habit: Habit
    let isDone: Bool
    let onToggle: () -> Void

    var body: some View {
        HoldToComplete(
            isDone: isDone,
            accessibilityLabel: isDone ? "\(habit.name), done today" : "\(habit.name) today",
            onToggle: onToggle
        ) { hold in
            HStack(spacing: Theme.Spacing.md) {
                HoldRing(fill: hold.fill, isDone: isDone, size: Theme.Size.holdRingLarge) {
                    Image(systemName: habit.symbol)
                        .font(.title2)
                        .foregroundStyle(isDone ? Theme.onAccent : Theme.accent)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(isDone ? "Done today" : "Hold to mark done")
                        .font(Theme.Typeface.label)
                    Text(isDone ? "Hold again to undo." : "Keep holding until the ring closes.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(isDone ? Theme.onAccentSecondary : Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentTransition(.opacity)
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isDone ? Theme.onAccent : Theme.track)
                    .contentTransition(.symbolEffect(.replace))
            }
            .foregroundStyle(isDone ? Theme.onAccent : Theme.ink)
            .padding(Theme.Spacing.md)
            .key(fill: isDone ? Theme.accent : Theme.surface, isPressed: hold.isPressing)
            .animation(Motion.step, value: isDone)
        }
    }
}
