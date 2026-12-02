import SwiftUI

/// The keys due today, two to a row (one at accessibility text sizes so names never clip), with the
/// first-run hold hint under them.
struct HabitBoard: View {
    let habits: [Habit]
    let today: Date
    let showsHint: Bool
    let onToggle: (Habit) -> Void
    let onOpen: (Habit) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm),
            count: dynamicTypeSize.isAccessibilitySize ? 1 : 2
        )
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(habits) { habit in
                    HabitTile(
                        habit: habit,
                        isDone: habit.isDone(on: today),
                        streak: StreakMath.stats(for: habit.record, today: today).currentStreak,
                        onToggle: { onToggle(habit) },
                        onOpen: { onOpen(habit) }
                    )
                }
            }
            if showsHint {
                HoldHint()
                    .transition(.opacity)
            }
        }
        .animation(Motion.step, value: showsHint)
    }
}
