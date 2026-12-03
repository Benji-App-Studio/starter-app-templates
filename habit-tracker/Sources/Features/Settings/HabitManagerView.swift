import SwiftData
import SwiftUI

/// Every habit in one list: drag to reorder, swipe to archive or hide; archived habits below, ready to
/// restore or delete with a swipe or a long press.
struct HabitManagerView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.sortOrder) private var active: [Habit]
    @Query(filter: #Predicate<Habit> { $0.isArchived }, sort: \Habit.name) private var archived: [Habit]
    @Query(filter: #Predicate<Habit> { !$0.isArchived }) private var activeAll: [Habit]
    @State private var editing: Habit?
    /// An archived habit waiting for its delete to be confirmed.
    @State private var deleting: Habit?
    /// Counts restores, each one a light tap.
    @State private var restores = 0

    var body: some View {
        List {
            Section("Active") {
                ForEach(active) { habit in
                    row(habit)
                        .swipeActions {
                            Button("Archive", systemImage: "archivebox") {
                                HabitActions.setArchived(true, for: habit, remindersEnabled: model.remindersEnabled, in: context)
                            }
                            .tint(Theme.secondary)
                            Button(habit.isHidden ? "Unhide" : "Hide", systemImage: habit.isHidden ? "eye" : "eye.slash") {
                                HabitActions.setHidden(!habit.isHidden, for: habit, in: context)
                            }
                            .tint(Theme.streak)
                        }
                }
                .onMove(perform: move)
            }
            if !archived.isEmpty {
                Section("Archived") {
                    ForEach(archived) { habit in
                        row(habit)
                            .swipeActions {
                                Button("Delete", systemImage: "trash", role: .destructive) { deleting = habit }
                                Button("Restore", systemImage: "arrow.uturn.backward") { restore(habit) }
                                    .tint(Theme.success)
                            }
                            // The same two actions on a long press, for anyone who does not swipe.
                            .contextMenu {
                                Button("Restore", systemImage: "arrow.uturn.backward") { restore(habit) }
                                Button("Delete", systemImage: "trash", role: .destructive) { deleting = habit }
                            }
                    }
                }
            }
        }
        .overlay {
            if active.isEmpty && archived.isEmpty {
                ContentUnavailableView("No habits", systemImage: "list.bullet", description: Text("Habits you add on Home show up here."))
            }
        }
        .scrollContentBackground(.hidden)
        // Room for the floating smiley under the last row.
        .contentMargins(.bottom, Theme.Size.moodButton + Theme.Spacing.md, for: .scrollContent)
        .background(Theme.background)
        .navigationTitle("Habit Manager")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbar { EditButton() }
        .sensoryFeedback(.warning, trigger: deleting) { _, new in new != nil }
        .sensoryFeedback(.impact(weight: .light), trigger: restores)
        // The habit rides in `presenting`, because the dismissal clears `deleting` before the button runs.
        .confirmationDialog(
            "Delete \(deleting?.name ?? "habit")?",
            isPresented: Binding(isPresented: deleting != nil) { deleting = nil },
            titleVisibility: .visible,
            presenting: deleting
        ) { habit in
            Button("Delete", role: .destructive) { HabitActions.delete(habit, in: context) }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("Its history goes too. This cannot be undone.")
        }
        .sheet(item: $editing) { habit in
            NavigationStack { HabitEditorView(habit: habit) }
        }
    }

    private func row(_ habit: Habit) -> some View {
        Button { editing = habit } label: {
            HStack(spacing: Theme.Spacing.sm) {
                HabitIconTile(icon: habit.icon, color: habit.color)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(habit.name).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                    Text(Weekdays.describe(habit.daySet) + (habit.isHidden ? " · Hidden" : ""))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
        }
    }

    private func move(from source: IndexSet, to destination: Int) {
        var order = active
        order.move(fromOffsets: source, toOffset: destination)
        HabitActions.reorder(order, in: context)
    }

    private func restore(_ habit: Habit) {
        guard model.canAddHabit(activeCount: activeAll.count) else {
            model.paywallRequest = true
            return
        }
        HabitActions.setArchived(false, for: habit, remindersEnabled: model.remindersEnabled, in: context)
        restores += 1
    }
}
