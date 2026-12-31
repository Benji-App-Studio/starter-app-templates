import SwiftData
import SwiftUI

/// A finished workout: total volume, the scoreboard, its note, the records it set and every set,
/// one card per exercise. Tap a set to put it right; Delete asks first.
struct WorkoutDetailView: View {
    let workout: Workout

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var customExercises: [CustomExercise]
    @State private var confirmsDelete = false
    @State private var editing: WorkoutSet?

    var body: some View {
        if workout.isDeleted || workout.modelContext == nil {
            EmptyState(mark: .rack, title: "Workout gone", message: "This workout was deleted.")
                .padding(Theme.Spacing.gutter)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(Theme.background)
        } else {
            content
        }
    }

    @ViewBuilder private var content: some View {
        let index = ExerciseIndex(custom: customExercises)
        let sets = workout.orderedSets
        let records = sets.filter(\.isPR)
        let groups = ExerciseGroup.group(sets)
        let note = WorkoutNotes.text(for: workout)

        ScrollView {
            LazyVStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ScreenHeader(title: workout.name, subtitle: "\(Formats.relativeDate(workout.startedAt)), \(Formats.time(workout.startedAt))")
                HeroNumber(value: Formats.volume(workout.volumeKg, model.units), unit: model.units.rawValue, caption: "Total volume")
                HStack(spacing: Theme.Spacing.xs) {
                    StatCell(label: "Time", value: Formats.duration(workout.duration))
                        .cardBackground()
                    StatCell(label: "Sets", value: "\(workout.completedSets.count)")
                        .cardBackground()
                    StatCell(label: "Records", value: "\(workout.recordCount)", tint: workout.recordCount > 0 ? Theme.record : Theme.ink)
                        .cardBackground()
                }
                if !note.isEmpty {
                    Label {
                        Text(note)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } icon: {
                        Image(systemName: "note.text")
                            .foregroundStyle(Theme.muted)
                    }
                    .padding(Theme.Spacing.md)
                    .cardBackground()
                    .accessibilityLabel("Note: \(note)")
                }
                if !records.isEmpty {
                    RecordsPanel(sets: records, index: index, units: model.units)
                }

                ForEach(groups) { group in
                    VStack(spacing: 0) {
                        LoggedBlockHeader(info: index.info(group.exerciseID))
                        ForEach(group.sets) { set in
                            TableDivider()
                            Button { editing = set } label: {
                                LoggedSetRow(set: set, units: model.units)
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityHint("Changes or deletes this set")
                        }
                    }
                    .cardBackground()
                }

                Button("Delete workout", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.danger)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    .confirmationDialog("Delete this workout?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        Button("Delete", role: .destructive, action: delete)
                    } message: {
                        Text("Its sets and any records from it are removed from your history. This can't be undone.")
                    }
                    .padding(.top, Theme.Spacing.md)
                    .padding(.bottom, Theme.Spacing.section)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editing) { EditSetSheet(set: $0, exerciseName: index.name($0.exerciseID)) }
        .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new }
    }

    /// Leaves the screen first, then deletes, so nothing on screen reads a deleted workout.
    private func delete() {
        let doomed = workout
        dismiss()
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            WorkoutActions.delete(doomed, in: context)
        }
    }
}
