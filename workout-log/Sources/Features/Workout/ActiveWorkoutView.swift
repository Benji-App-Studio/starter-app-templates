import SwiftData
import SwiftUI

/// The live set table: scrub weight and reps, check a set, rest, repeat. Each exercise is a table
/// under a pinned header; checking a set fills blanks from last time, tints the row, flags a record
/// and starts the rest timer.
struct ActiveWorkoutView: View {
    let workout: Workout
    let onFinish: (Workout) -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Workout.startedAt) private var history: [Workout]
    @Query private var customExercises: [CustomExercise]
    @State private var timer = RestTimer()
    @State private var commit: SetCommit?
    @State private var uncheckTicks = 0
    @State private var showsPicker = false
    @State private var confirmsDiscard = false
    @State private var showsNothingChecked = false
    @State private var showsNeedsReps = false
    @State private var finishTicks = 0

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let groups = ExerciseGroup.group(workout.sets)
        let best = RecordMath.bestWeights(in: history, excluding: workout)
        let records = RecordMath.personalRecords(workout.sets.map(RecordCandidate.init), previousBest: best)

        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                WorkoutStatsStrip(workout: workout, units: model.units)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.xs)

                if groups.isEmpty {
                    EmptyState(mark: .rack, title: "Empty workout", message: "Add an exercise and its sets appear here, ready to log.")
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.section)
                }

                ForEach(groups) { group in
                    let lastTime = RecordMath.previousSets(of: group.exerciseID, in: history, excluding: workout)
                    Section {
                        TablePanel {
                            SetTableHeader(units: model.units)
                            ForEach(group.sets) { set in
                                TableDivider()
                                SetRowView(
                                    set: set,
                                    previous: lastTime.indices.contains(set.setNumber - 1) ? lastTime[set.setNumber - 1] : nil,
                                    units: model.units,
                                    isRecord: records.contains(set.persistentModelID)
                                ) {
                                    toggle(set, hint: lastTime.indices.contains(set.setNumber - 1) ? lastTime[set.setNumber - 1] : nil, best: best)
                                }
                            }
                            TableDivider()
                            AddSetRow(exerciseName: index.name(group.exerciseID)) { addSet(to: group) }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    } header: {
                        ExerciseBlockHeader(
                            info: index.info(group.exerciseID),
                            lastTime: lastTime,
                            bestKg: best[group.exerciseID],
                            units: model.units,
                            canRemoveSet: group.sets.count > 1,
                            onAddSet: { addSet(to: group) },
                            onRemoveSet: { removeLastSet(of: group) },
                            onRemoveExercise: { removeExercise(group) }
                        )
                    }
                }

                SecondaryButton(title: "Add exercise", systemImage: "plus") { showsPicker = true }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.xl)
                    .padding(.bottom, Theme.Spacing.section)
            }
            .animation(reduceMotion ? nil : Motion.step, value: groups.map(\.sets.count))
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if timer.isRunning {
                RestPanel(timer: timer, onDismiss: skipRest)
                    .transition(Motion.panelTransition(reduceMotion: reduceMotion))
            }
        }
        .task(id: timer.endsAt) { await waitForRest() }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Discard workout", systemImage: "xmark") { confirmsDiscard = true }
                    .labelStyle(.iconOnly)
                    .confirmationDialog("Discard this workout?", isPresented: $confirmsDiscard, titleVisibility: .visible) {
                        Button("Discard", role: .destructive, action: discard)
                        Button("Keep going", role: .cancel) {}
                    } message: {
                        Text("Nothing from it will be saved.")
                    }
            }
            ToolbarItem(placement: .principal) {
                Text(workout.name)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Finish", action: finish)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.accent)
            }
        }
        .sheet(isPresented: $showsPicker) {
            ExercisePickerView(excluded: []) { ids in
                WorkoutActions.addExercises(ids, to: workout, history: history, in: context)
            }
        }
        .alert("How many reps?", isPresented: $showsNeedsReps) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Add the reps before checking the set off.")
        }
        .alert("No sets checked off", isPresented: $showsNothingChecked) {
            Button("Keep going", role: .cancel) {}
            Button("Discard workout", role: .destructive, action: discard)
        } message: {
            Text("Check a set when you finish it, or discard the workout.")
        }
        .sensoryFeedback(trigger: commit) { _, new in
            new?.isRecord == true ? .success : .impact(weight: .heavy)
        }
        .sensoryFeedback(.selection, trigger: uncheckTicks)
        .sensoryFeedback(.success, trigger: timer.finishCount)
        .sensoryFeedback(.success, trigger: finishTicks)
    }

    /// Checks or unchecks a set. Checking fills blanks from last time, needs reps, and starts the rest.
    private func toggle(_ set: WorkoutSet, hint: SetValues?, best: [String: Double]) {
        if set.completed {
            set.completed = false
            uncheckTicks += 1
            return
        }
        let weight = set.weightKg ?? hint?.weightKg
        guard let reps = set.reps ?? hint?.reps else {
            showsNeedsReps = true
            return
        }
        set.weightKg = weight
        set.reps = reps
        set.completed = true
        let records = RecordMath.personalRecords(workout.sets.map(RecordCandidate.init), previousBest: best)
        commit = SetCommit(count: (commit?.count ?? 0) + 1, isRecord: records.contains(set.persistentModelID))
        withAnimation(Motion.panel) { timer.start(seconds: model.restSeconds) }
    }

    private func addSet(to group: ExerciseGroup) {
        WorkoutActions.addSet(to: workout, exerciseID: group.exerciseID, position: group.position, number: group.sets.count + 1, in: context)
        try? context.save()
    }

    private func removeLastSet(of group: ExerciseGroup) {
        guard group.sets.count > 1, let last = group.sets.last else { return }
        WorkoutActions.removeSet(last, in: context)
    }

    private func removeExercise(_ group: ExerciseGroup) {
        WorkoutActions.removeExercise(at: group.position, from: workout, in: context)
    }

    private func skipRest() {
        withAnimation(Motion.panel) { timer.skip() }
    }

    /// Sleeps until the rest is over, shows "Go" for a moment, then lets the panel go.
    private func waitForRest() async {
        guard let endsAt = timer.endsAt, !timer.isDone else { return }
        let wait = endsAt.timeIntervalSinceNow
        if wait > 0 {
            try? await Task.sleep(for: .seconds(wait))
        }
        guard !Task.isCancelled, timer.endsAt == endsAt else { return }
        timer.markDone()
        try? await Task.sleep(for: Motion.restDoneHold)
        guard !Task.isCancelled, timer.endsAt == endsAt else { return }
        skipRest()
    }

    private func finish() {
        guard workout.sets.contains(where: \.completed) else {
            showsNothingChecked = true
            return
        }
        timer.skip()
        WorkoutActions.finish(workout, history: history, in: context)
        finishTicks += 1
        onFinish(workout)
    }

    /// Closes the cover first, then deletes, so nothing on screen reads a deleted workout.
    private func discard() {
        let doomed = workout
        dismiss()
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            WorkoutActions.delete(doomed, in: context)
        }
    }
}
