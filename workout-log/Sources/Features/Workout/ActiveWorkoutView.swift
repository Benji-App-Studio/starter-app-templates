import SwiftData
import SwiftUI

/// The live log: notes and the rest length, then each exercise as a card with its rank over its set
/// table. Checking a set fills blanks from last time, turns the row green, flags a record and starts
/// the rest timer. The screen owns the keyboard focus, so the number pad's toolbar can move Next along the table (weight,
/// reps, next set). The rest dock stays low, and the next set scrolls into sight above it.
struct ActiveWorkoutView: View {
    let workout: Workout
    let onFinish: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Workout.startedAt) private var history: [Workout]
    @Query private var customExercises: [CustomExercise]
    @Query private var weighIns: [BodyWeightEntry]
    @FocusState private var focus: SetField?
    @FocusState private var notesFocused: Bool
    /// Set by Next; the scroll view brings that row into view, then it takes the keyboard.
    @State private var pendingFocus: SetField?
    /// The set after the one just checked; the log scrolls it into sight.
    @State private var nextUp: PersistentIdentifier?
    /// The set whose check was refused for missing reps.
    @State private var missingReps: PersistentIdentifier?
    @State private var commit: SetCommit?
    @State private var uncheckTicks = 0
    @State private var addTicks = 0
    @State private var notes = ""
    @State private var showsPicker = false

    private var timer: RestTimer { navigator.rest }

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let groups = ExerciseGroup.group(workout.sets)
        let fields = SetField.order(groups)
        let best = RecordMath.bestWeights(in: history, excluding: workout)
        let records = RecordMath.personalRecords(workout.sets.map(RecordCandidate.init), previousBest: best)
        let ranks = RankMath.exerciseRanks(
            in: history.filter { $0.finishedAt != nil },
            index: index,
            bodyweightKg: Bodyweight.current(weighIns, profile: model.profile)
        )

        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    NotesField(text: $notes, isFocused: $notesFocused)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.xs)
                    RestLengthRow(seconds: model.restSeconds) { model.restSeconds = $0 }
                        .padding(.horizontal, Theme.Spacing.gutter)

                    if groups.isEmpty {
                        EmptyState(
                            mark: .rack,
                            title: "Empty workout",
                            message: "Add an exercise and its sets appear here, ready to log.",
                            actionTitle: "Add exercise"
                        ) { showsPicker = true }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.lg)
                    }

                    ForEach(groups) { group in
                        let lastTime = RecordMath.previousSets(of: group.exerciseID, in: history, excluding: workout)
                        VStack(alignment: .leading, spacing: 0) {
                            ExerciseBlockHeader(
                                info: index.info(group.exerciseID),
                                group: group,
                                rank: ranks[group.exerciseID],
                                lastTime: lastTime,
                                units: model.units,
                                onAddSet: { addSet(to: group) },
                                onRemoveSet: { removeLastSet(of: group) },
                                onRemoveExercise: { removeExercise(group) }
                            )
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .padding(.bottom, Theme.Spacing.xs)
                            SetTableHeader(units: model.units)
                            ForEach(group.sets) { set in
                                let previous = lastTime.indices.contains(set.setNumber - 1) ? lastTime[set.setNumber - 1] : nil
                                SetRowView(
                                    set: set,
                                    previous: previous,
                                    units: model.units,
                                    isRecord: records.contains(set.persistentModelID),
                                    needsReps: missingReps == set.persistentModelID && set.reps == nil && !set.completed,
                                    focus: $focus
                                ) {
                                    toggle(set, hint: previous, best: best)
                                }
                                .id(set.persistentModelID)
                            }
                            AddSetRow(exerciseName: index.name(group.exerciseID)) { addSet(to: group) }
                                .padding(.horizontal, Theme.Spacing.gutter)
                                .padding(.top, Theme.Spacing.xs)
                        }
                        .padding(.top, Theme.Spacing.xs)
                        .id(SetField.tableID(group.position))
                    }

                    if !groups.isEmpty {
                        PrimaryButton(title: "Exercise", systemImage: "plus") { showsPicker = true }
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .padding(.top, Theme.Spacing.md)
                            .padding(.bottom, Theme.Spacing.section)
                            .accessibilityLabel("Add exercise")
                    }
                }
                .animation(reduceMotion ? nil : Motion.step, value: groups.map(\.sets.count))
            }
            .onChange(of: nextUp) { _, next in
                guard let next else { return }
                bringUp(next, using: proxy)
            }
            .onChange(of: pendingFocus) { _, target in
                guard let target else { return }
                moveFocus(to: target, using: proxy)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .safeAreaInset(edge: .top, spacing: 0) {
            LoggerHeader(workout: workout, units: model.units) {
                LeaveWorkoutButton(message: leaveMessage, onKeep: leaveForLater, onDiscard: discard)
            } finish: {
                FinishWorkoutButton(hasCheckedSets: !workout.completedSets.isEmpty, message: finishMessage(records: records.count),
                                    onFinish: finish, onDiscard: discard)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if timer.isRunning {
                RestDock(timer: timer, onSkip: skipRest)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
            }
        }
        .task(id: timer.endsAt) { await waitForRest() }
        .onAppear { notes = WorkoutNotes.text(for: workout) }
        .onChange(of: notes) { _, text in WorkoutNotes.set(text, for: workout) }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { settleStaleRest() }
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                if focus != nil {
                    Button("Next") { advance(in: fields) }
                        .disabled(next(after: focus, in: fields) == nil)
                }
                Button("Done") {
                    focus = nil
                    notesFocused = false
                }
                .bold()
            }
        }
        .sheet(isPresented: $showsPicker) {
            ExercisePickerView(excluded: []) { ids in
                WorkoutActions.addExercises(ids, to: workout, history: history, in: context)
            }
        }
        .sensoryFeedback(trigger: commit) { _, new in
            new?.isRecord == true ? .success : .impact(weight: .heavy)
        }
        .sensoryFeedback(.selection, trigger: uncheckTicks)
        .sensoryFeedback(.impact(weight: .light), trigger: addTicks)
        .sensoryFeedback(.success, trigger: timer.finishCount)
    }

    // MARK: Copy for the dialogs

    private var leaveMessage: String {
        let checked = workout.completedSets.count
        guard checked > 0 else {
            return "Nothing is checked off yet. Keep it for later and resume it from Home, or discard it."
        }
        return "Keep it with \(Formats.count(checked, "checked set")) and resume it from Home, or discard it and lose what you logged."
    }

    private func finishMessage(records: Int) -> String {
        let checked = workout.completedSets
        guard !checked.isEmpty else {
            return "Check a set when you finish it, or discard the workout."
        }
        var lines = ["Saves \(Formats.count(checked.count, "set")) from \(Formats.count(workout.exerciseCount, "exercise")), \(Formats.volume(workout.volumeKg, model.units)) \(model.units.rawValue) in all."]
        if records > 0 {
            lines.append("\(records == 1 ? "1 new record" : "\(records) new records").")
        }
        let unchecked = workout.sets.count - checked.count
        if unchecked > 0 {
            lines.append("\(Formats.count(unchecked, "set")) not checked off \(unchecked == 1 ? "is" : "are") left out.")
        }
        return lines.joined(separator: " ")
    }

    // MARK: Sets

    /// Checks or unchecks a set. Checking fills blanks from last time, needs reps, and starts the rest.
    private func toggle(_ set: WorkoutSet, hint: SetValues?, best: [String: Double]) {
        if set.completed {
            set.completed = false
            uncheckTicks += 1
            return
        }
        let weight = set.weightKg ?? hint?.weightKg
        guard let reps = set.reps ?? hint?.reps else {
            missingReps = set.persistentModelID
            focus = SetField(set, .reps)
            return
        }
        missingReps = nil
        set.weightKg = weight
        set.reps = reps
        set.completed = true
        let records = RecordMath.personalRecords(workout.sets.map(RecordCandidate.init), previousBest: best)
        commit = SetCommit(count: (commit?.count ?? 0) + 1, isRecord: records.contains(set.persistentModelID))
        if focus != nil { focus = nil }
        withAnimation(Motion.reduced(Motion.dockUp, reduceMotion: reduceMotion)) { timer.start(seconds: model.restSeconds) }
        nextUp = workout.orderedSets.first { !$0.completed && ($0.exercisePosition, $0.setNumber) > (set.exercisePosition, set.setNumber) }?.persistentModelID
    }

    private func addSet(to group: ExerciseGroup) {
        addTicks += 1
        WorkoutActions.addSet(to: workout, exerciseID: group.exerciseID, position: group.position, number: group.sets.count + 1, in: context)
        try? context.save()
    }

    private func removeLastSet(of group: ExerciseGroup) {
        focus = nil
        if let last = group.sets.last { WorkoutActions.removeSet(last, in: context) }
    }

    private func removeExercise(_ group: ExerciseGroup) {
        focus = nil
        WorkoutActions.removeExercise(at: group.position, from: workout, in: context)
    }

    // MARK: Keyboard

    private func next(after field: SetField?, in fields: [SetField]) -> SetField? {
        guard let field, let position = fields.firstIndex(of: field), position + 1 < fields.count else { return nil }
        return fields[position + 1]
    }

    private func advance(in fields: [SetField]) {
        pendingFocus = next(after: focus, in: fields)
    }

    /// Brings the next set to the middle once the rest dock is up, so it is never behind it.
    private func bringUp(_ next: PersistentIdentifier, using proxy: ScrollViewProxy) {
        Task {
            try? await Task.sleep(for: Motion.beforeMoment)
            withAnimation(reduceMotion ? nil : Motion.turn) { proxy.scrollTo(next, anchor: .center) }
        }
    }

    /// The lazy table may not have built the next exercise yet: bring its table in first, then centre
    /// the row, and only then hand it the keyboard. Within one exercise the row already exists.
    private func moveFocus(to target: SetField, using proxy: ScrollViewProxy) {
        let crossesTable = focus?.group != target.group
        Task {
            if crossesTable {
                proxy.scrollTo(SetField.tableID(target.group), anchor: .top)
                try? await Task.sleep(for: Motion.focusHandoff)
            }
            withAnimation(reduceMotion ? nil : Motion.step) {
                proxy.scrollTo(target.set, anchor: .center)
            }
            try? await Task.sleep(for: Motion.focusHandoff)
            focus = target
            pendingFocus = nil
        }
    }

    // MARK: Rest

    private func skipRest() {
        withAnimation(Motion.reduced(Motion.dockDown, reduceMotion: reduceMotion)) { timer.skip() }
    }

    /// Sleeps until the rest is over, shows "Go" for a moment, then lets the dock go. A rest that ran
    /// out while the app was away closes without the "Go" moment.
    private func waitForRest() async {
        guard let endsAt = timer.endsAt, timer.isRunning, !timer.isDone else { return }
        let wait = endsAt.timeIntervalSinceNow
        if wait > 0 {
            try? await Task.sleep(for: .seconds(wait))
        }
        guard !Task.isCancelled, timer.isRunning, timer.endsAt == endsAt else { return }
        if -endsAt.timeIntervalSinceNow > Motion.restStale {
            skipRest()
            return
        }
        timer.markDone()
        try? await Task.sleep(for: Motion.restDoneHold)
        guard !Task.isCancelled, timer.isRunning, timer.endsAt == endsAt else { return }
        skipRest()
    }

    /// Back from the background: the clock is wall-clock, so only a rest that is long over needs closing.
    private func settleStaleRest() {
        guard timer.isRunning, let endsAt = timer.endsAt, -endsAt.timeIntervalSinceNow > Motion.restStale else { return }
        skipRest()
    }

    // MARK: Leaving

    private func finish() {
        guard !workout.completedSets.isEmpty else { return }
        focus = nil
        notesFocused = false
        onFinish()
    }

    /// Closes the cover; the workout stays open in SwiftData and the rest timer keeps running.
    private func leaveForLater() {
        focus = nil
        notesFocused = false
        dismiss()
    }

    /// Closes the cover first, then deletes, so nothing on screen reads a deleted workout.
    private func discard() {
        let doomed = workout
        focus = nil
        notesFocused = false
        timer.skip()
        dismiss()
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            WorkoutActions.delete(doomed, in: context)
        }
    }
}
