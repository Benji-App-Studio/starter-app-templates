import SwiftData
import SwiftUI

/// Which habits race in Group.
struct GroupPicker: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.sortOrder) private var habits: [Habit]

    var body: some View {
        NavigationStack {
            List(habits) { habit in
                @Bindable var habit = habit
                Toggle(isOn: $habit.inGroup) {
                    HStack(spacing: Theme.Spacing.sm) {
                        HabitIconTile(icon: habit.icon, color: habit.color)
                        Text(habit.name).font(Theme.Typeface.body)
                    }
                }
                .tint(Theme.accent)
            }
            .overlay {
                if habits.isEmpty {
                    ContentUnavailableView("No habits", systemImage: "list.bullet", description: Text("Add a habit on Home first."))
                }
            }
            .navigationTitle("Race")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        try? context.save()
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
