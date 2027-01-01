import SwiftUI

/// A habit in a list: small icon, name, one line.
struct HabitRow: View {
    let habit: Habit
    let detail: String

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            StampIcon(icon: habit.icon, ink: habit.color)
            VStack(alignment: .leading, spacing: 1) {
                Text(habit.name)
                    .font(Theme.Typeface.bodyStrong)
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .frame(minHeight: 56)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
