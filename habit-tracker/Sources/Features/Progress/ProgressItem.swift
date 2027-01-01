import Foundation

/// A habit with its days worked out once for the whole page.
struct ProgressItem: Identifiable {
    let habit: Habit
    let record: HabitRecord

    var id: UUID { habit.id }
}
