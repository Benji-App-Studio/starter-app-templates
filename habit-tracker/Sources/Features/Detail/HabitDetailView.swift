import SwiftData
import SwiftUI

/// One habit, pushed from Today or Progress. Guards against a habit deleted elsewhere (Settings, or
/// this screen on its way out), which must never be read.
struct HabitDetailView: View {
    let habit: Habit

    var body: some View {
        if habit.isDeleted || habit.modelContext == nil {
            Theme.background.ignoresSafeArea()
        } else {
            HabitDetailContent(habit: habit)
        }
    }
}
