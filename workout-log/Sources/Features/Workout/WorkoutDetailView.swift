import SwiftData
import SwiftUI

/// A finished workout: total volume, the scoreboard, the records it set and every set. Also the
/// screen a session ends on, where it says "Workout saved" and has a Done button.
struct WorkoutDetailView: View {
    let workout: Workout
    var celebrate = false

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var customExercises: [CustomExercise]
    @State private var shownVolume: Double = 0
    @State private var confirmsDelete = false

    var body: some View {
        if workout.isDeleted || workout.modelContext == nil {
            Text("This workout is no longer here.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(Theme.Spacing.gutter)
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

        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        if celebrate {
                            Text("Workout saved")
                                .font(Theme.Typeface.label)
                                .foregroundStyle(Theme.accent)
                        }
                        ScreenHeader(title: workout.name, subtitle: "\(Formats.relativeDate(workout.startedAt)), \(Formats.time(workout.startedAt))")
                    }
                    HeroNumber(value: Formats.volume(shownVolume, model.units), unit: model.units.rawValue, caption: "Total volume")
                    StatStrip {
                        StatCell(label: "Time", value: Formats.duration(workout.duration))
                        StatCell(label: "Sets", value: "\(workout.completedSets.count)")
                        StatCell(label: "Exercises", value: "\(workout.exerciseCount)")
                        StatCell(label: "Records", value: "\(workout.recordCount)", tint: workout.recordCount > 0 ? Theme.record : Theme.ink)
                    }
                    if !records.isEmpty {
                        RecordsPanel(sets: records, index: index, units: model.units)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)

                ForEach(groups) { group in
                    Section {
                        TablePanel {
                            ForEach(group.sets.enumerated(), id: \.element.id) { offset, set in
                                if offset > 0 { TableDivider() }
                                LoggedSetRow(set: set, units: model.units)
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    } header: {
                        LoggedBlockHeader(info: index.info(group.exerciseID))
                    }
                }

                Button("Delete workout", role: .destructive) { confirmsDelete = true }
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.danger)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.xl)
                    .padding(.bottom, Theme.Spacing.section)
                    .confirmationDialog("Delete this workout?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        Button("Delete", role: .destructive, action: delete)
                    } message: {
                        Text("Its sets and any records from it are removed from your history.")
                    }
            }
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if celebrate {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                }
            }
        }
        .onAppear(perform: showVolume)
    }

    /// The saved screen counts the volume up once; anywhere else, or under Reduce Motion, it is simply shown.
    private func showVolume() {
        guard celebrate, !reduceMotion else {
            shownVolume = workout.volumeKg
            return
        }
        withAnimation(Motion.panel) { shownVolume = workout.volumeKg }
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
