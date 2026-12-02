import SwiftUI

/// The keys due today, two to a row (one at accessibility text sizes so names never clip), ending
/// in an empty socket that adds a habit, with the first-run hold hint under them. A `Grid` rather
/// than a lazy grid so every key in a row, the socket included, takes the row's full height.
struct HabitBoard: View {
    let habits: [Habit]
    let today: Date
    let showsHint: Bool
    let remindersEnabled: Bool
    let onToggle: (Habit) -> Void
    let onOpen: (Habit) -> Void
    let onAdd: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let columns = dynamicTypeSize.isAccessibilitySize ? 1 : 2
        // One slot per habit plus the socket.
        let rows = (habits.count + 1 + columns - 1) / columns
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
                ForEach(0..<rows, id: \.self) { row in
                    GridRow {
                        ForEach(0..<columns, id: \.self) { column in
                            slot(row * columns + column)
                        }
                    }
                }
            }
            if showsHint {
                HoldHint()
                    .transition(.opacity)
            }
        }
        .animation(Motion.step, value: showsHint)
    }

    @ViewBuilder private func slot(_ index: Int) -> some View {
        if index < habits.count {
            let habit = habits[index]
            let record = habit.record
            HabitTile(
                habit: habit,
                record: record,
                today: today,
                streak: StreakMath.stats(for: record, today: today).currentStreak,
                remindersEnabled: remindersEnabled,
                onToggle: { onToggle(habit) },
                onOpen: { onOpen(habit) }
            )
            .id(habit.id)
        } else if index == habits.count {
            AddSocket(title: "Add a habit", isTile: true, action: onAdd)
        } else {
            Color.clear
                .gridCellUnsizedAxes([.horizontal, .vertical])
        }
    }
}
