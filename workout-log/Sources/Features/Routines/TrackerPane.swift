import SwiftData
import SwiftUI

/// The Tracker: resume an open workout, make a routine or start empty, then "My Routines" with a
/// card per routine. With none saved, one empty state points at New routine.
struct TrackerPane: View {
    let routines: [Routine]
    let openWorkout: Workout?
    let onResume: () -> Void
    let onStart: (Routine?) -> Void
    let onNew: () -> Void
    let onEdit: (Routine) -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var customExercises: [CustomExercise]
    @State private var duplicateTicks = 0

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                if let openWorkout {
                    ResumeCard(workout: openWorkout, onResume: onResume)
                        .transition(.opacity)
                }
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    TrackerActionCard(title: "New routine", detail: "Save the exercises you repeat", systemImage: "plus.circle.fill", action: onNew)
                    TrackerActionCard(title: "Empty workout", detail: "Pick exercises as you go", systemImage: "bolt.fill") { onStart(nil) }
                }
                .fixedSize(horizontal: false, vertical: true)

                Text("Routines")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)

                if routines.isEmpty {
                    EmptyState(
                        mark: .rack,
                        title: "No routines yet",
                        message: "A routine is a list of exercises you do together. Make one and start it here.",
                        actionTitle: "New routine",
                        action: onNew
                    )
                } else {
                    RoutineFolder(count: routines.count) {
                        LazyVStack(spacing: Theme.Spacing.sm) {
                            ForEach(routines) { routine in
                                RoutineCard(
                                    routine: routine,
                                    index: index,
                                    onStart: { onStart(routine) },
                                    onEdit: { onEdit(routine) },
                                    onDuplicate: { duplicate(routine) },
                                    onDelete: { delete(routine) }
                                )
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
            .animation(reduceMotion ? nil : Motion.step, value: routines.count)
            .animation(reduceMotion ? nil : Motion.step, value: openWorkout == nil)
        }
        .background(Theme.background)
        .sensoryFeedback(.success, trigger: duplicateTicks)
    }

    /// Saves a copy named "… copy" right after the routines.
    private func duplicate(_ routine: Routine) {
        var draft = RoutineDraft(routine)
        let suffix = " copy"
        draft.name = String(routine.name.prefix(TrainingOptions.routineNameLimit - suffix.count)) + suffix
        if RoutineActions.save(draft, to: nil, in: context) {
            duplicateTicks += 1
        }
    }

    /// Lets the confirmation close first, then deletes, so nothing on screen reads a deleted routine.
    private func delete(_ routine: Routine) {
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            RoutineActions.delete(routine, in: context)
        }
    }
}
