import SwiftData
import SwiftUI

/// Every habit in one list: drag to change the order, tap to edit, swipe to hide or archive. Archived
/// habits are below, with their days and prints, to bring back or delete.
struct HabitManagerView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.sortOrder) private var active: [Habit]
    @Query(filter: #Predicate<Habit> { $0.isArchived }, sort: \Habit.name) private var archived: [Habit]
    @State private var editing: Habit?
    /// An archived habit waiting for its delete to be confirmed.
    @State private var deleting: Habit?
    /// Counts the habits brought back, each one a light tap.
    @State private var restored = 0

    var body: some View {
        List {
            Section {
                ForEach(active) { habit in
                    row(habit)
                        .swipeActions { activeActions(habit) }
                        .contextMenu { activeActions(habit) }
                }
                .onMove(perform: move)
            } header: {
                header("On Today")
            }
            if !archived.isEmpty {
                Section {
                    ForEach(archived) { habit in
                        row(habit)
                            .swipeActions { archivedActions(habit) }
                            .contextMenu { archivedActions(habit) }
                    }
                } header: {
                    header("Archived")
                }
            }
        }
        .listStyle(.insetGrouped)
        .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
        .contentMargins(.bottom, Theme.Spacing.xl, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .overlay { if active.isEmpty && archived.isEmpty { empty } }
        .navigationTitle("All habits")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbar { if active.count > 1 { EditButton() } }
        .sensoryFeedback(.warning, trigger: deleting) { _, new in new != nil }
        .sensoryFeedback(.impact(weight: .light), trigger: restored)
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
            Text("Its days, memos and prints go too. This cannot be undone.")
        }
        .sheet(item: $editing) { habit in
            NavigationStack { HabitEditorView(habit: habit) }
        }
    }

    private var empty: some View {
        VStack(spacing: Theme.Spacing.sm) {
            DotView(mood: .curious, size: 110)
            Text("No habits yet")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            Text("Add one with the plus on Today.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
        }
    }

    private func header(_ title: String) -> some View {
        Text(title)
            .font(Theme.Typeface.name)
            .foregroundStyle(Theme.ink)
            .textCase(nil)
            .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Theme.Spacing.xs, trailing: 0))
    }

    private func row(_ habit: Habit) -> some View {
        Button { editing = habit } label: {
            HabitRow(habit: habit, detail: Weekdays.describe(habit.daySet) + (habit.isHidden ? ", hidden" : ""))
        }
        .listRowBackground(Theme.paper)
        .listRowInsets(EdgeInsets(top: 4, leading: Theme.Spacing.md, bottom: 4, trailing: Theme.Spacing.md))
    }

    @ViewBuilder
    private func activeActions(_ habit: Habit) -> some View {
        Button("Archive", systemImage: "archivebox") {
            HabitActions.setArchived(true, for: habit, today: model.today, in: context)
        }
        .tint(Theme.secondary)
        Button(habit.isHidden ? "Show" : "Hide", systemImage: habit.isHidden ? "eye" : "eye.slash") {
            HabitActions.setHidden(!habit.isHidden, for: habit, in: context)
        }
        .tint(HabitColor.sky.ink)
    }

    @ViewBuilder
    private func archivedActions(_ habit: Habit) -> some View {
        Button("Delete", systemImage: "trash", role: .destructive) { deleting = habit }
        Button("Bring back", systemImage: "arrow.uturn.backward") { restore(habit) }
            .tint(Theme.success)
    }

    private func move(from source: IndexSet, to destination: Int) {
        var order = active
        order.move(fromOffsets: source, toOffset: destination)
        HabitActions.reorder(order, in: context)
    }

    private func restore(_ habit: Habit) {
        guard model.canAddHabit(activeCount: active.count) else {
            model.paywallRequest = .moreHabits
            return
        }
        HabitActions.setArchived(false, for: habit, today: model.today, in: context)
        restored += 1
    }
}
