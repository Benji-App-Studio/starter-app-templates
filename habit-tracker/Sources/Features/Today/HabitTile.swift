import SwiftUI

/// A key on the board for one habit due today. Hold to check it off, tap to open it.
struct HabitTile: View {
    let habit: Habit
    let isDone: Bool
    let streak: Int
    let onToggle: () -> Void
    let onOpen: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HoldToComplete(
            isDone: isDone,
            accessibilityLabel: accessibilityLabel,
            onToggle: onToggle,
            onOpen: onOpen
        ) { hold in
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack(alignment: .top) {
                    HoldRing(fill: hold.fill, isDone: isDone) {
                        Image(systemName: habit.symbol)
                            .font(.title3)
                            .foregroundStyle(isDone ? Theme.onAccent : Theme.accent)
                    }
                    Spacer(minLength: Theme.Spacing.xs)
                    Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isDone ? Theme.onAccent : Theme.track)
                        .contentTransition(.symbolEffect(.replace))
                }
                Text(habit.name)
                    .font(Theme.Typeface.label)
                    // Two reserved lines keep a row of keys even; one key a row at large sizes can grow.
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? 5 : 2, reservesSpace: !dynamicTypeSize.isAccessibilitySize)
                    .frame(maxWidth: .infinity, alignment: .leading)
                StreakLine(streak: streak, isDone: isDone)
            }
            .foregroundStyle(isDone ? Theme.onAccent : Theme.ink)
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.keyMinHeight, alignment: .topLeading)
            .key(fill: isDone ? Theme.accent : Theme.surface, isPressed: hold.isPressing)
            .animation(Motion.step, value: isDone)
        }
    }

    private var accessibilityLabel: String {
        var parts = [habit.name]
        if isDone { parts.append("done today") }
        if streak > 0 { parts.append("\(streak) day streak") }
        return parts.joined(separator: ", ")
    }
}
