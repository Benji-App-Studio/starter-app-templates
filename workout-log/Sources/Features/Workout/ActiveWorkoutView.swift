import SwiftData
import SwiftUI

/// The live set table: scrub weight and reps, check a set, rest, repeat. Each exercise is a table
/// under a pinned header; checking a set fills blanks from last time, tints the row, flags a record
/// and starts the rest timer. The screen owns the keyboard focus, so the number pad's toolbar can
/// move Next along the table (weight, reps, next set) and the rest panel shrinks to one row while
/// the keyboard is up.
struct ActiveWorkoutView: View {
    let workout: Workout
    let onFinish: (Workout) -> Void

    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Workout.startedAt) private var history: [Workout]
    @Query private var customExercises: [CustomExercise]
    @FocusState private var focus: SetField?
    /// Set by Next; the scroll view brings that row into view, then it takes the keyboard.
    @State private var pendingFocus: SetField?
    /// The set whose check was refused for missing reps.
    @State private var missingReps: PersistentIdentifier?
    @State private var commit: SetCommit?
    @State private var uncheckTicks = 0
    @State private var showsPicker = false
    @State private var confirmsLeave = false
    @State private var confirmsFinish = false
    @State private var removal: PendingRemoval?
    @State private var confirmsRemoval = false
    @State private var finishTicks = 0
    @State private var saveFailed = false

    private var timer: RestTimer { navigator.rest }

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let groups = ExerciseGroup.group(workout.sets)
        let fields = SetField.order(groups)
        let best = RecordMath.bestWeights(in: history, excluding: workout)
        let records = RecordMath.personalRecords(workout.sets.map(RecordCandidate.init), previousBest: best)

        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    WorkoutStatsStrip(workout: workout, units: model.units)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.xs)

                    if groups.isEmpty {
                        EmptyState(
                            mark: .rack,
                            title: "Empty workout",
                            message: "Add an exercise and its sets appear here, ready to log.",
                            actionTitle: "Add exercise"
                        ) { showsPicker = true }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.section)
                    }

                    ForEach(groups) { group in
                        let lastTime = RecordMath.previousSets(of: group.exerciseID, in: history, excluding: workout)
                        Section {
                            TablePanel {
                                SetTableHeader(units: model.units)
                                ForEach(group.sets) { set in
                                    let previous = lastTime.indices.contains(set.setNumber - 1) ? lastTime[set.setNumber - 1] : nil
                                    TableDivider()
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
                                TableDivider()
                                AddSetRow(exerciseName: index.name(group.exerciseID)) { addSet(to: group) }
                            }
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .id(SetField.tableID(group.position))
                        } header: {
                            ExerciseBlockHeader(
                                info: index.info(group.exerciseID),
                                lastTime: lastTime,
                                bestKg: best[group.exerciseID],
                                units: model.units,
                                canRemoveSet: group.sets.count > 1,
                                onAddSet: { addSet(to: group) },
                                onRemoveSet: { removeLastSet(of: group, name: index.name(group.exerciseID)) },
                                onRemoveExercise: { removeExercise(group, name: index.name(group.exerciseID)) }
                            )
                        }
                    }

                    if !groups.isEmpty {
                        SecondaryButton(title: "Add exercise", systemImage: "plus") { showsPicker = true }
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .padding(.top, Theme.Spacing.xl)
                            .padding(.bottom, Theme.Spacing.section)
                    }
                }
                .animation(reduceMotion ? nil : Motion.step, value: groups.map(\.sets.count))
            }
            .onChange(of: pendingFocus) { _, target in
                guard let target else { return }
                moveFocus(to: target, using: proxy)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Group {
                if timer.isRunning {
                    if focus == nil {
                        RestPanel(timer: timer, onDismiss: skipRest)
                            .transition(Motion.panelTransition(reduceMotion: reduceMotion))
                    } else {
                        RestStrip(timer: timer, onSkip: skipRest)
                            .transition(.opacity)
                    }
                }
            }
            .animation(Motion.panel, value: focus == nil)
        }
        .task(id: timer.endsAt) { await waitForRest() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { settleStaleRest() }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Leave workout", systemImage: "xmark") { confirmsLeave = true }
                    .labelStyle(.iconOnly)
                    .confirmationDialog("Leave this workout?", isPresented: $confirmsLeave, titleVisibility: .visible) {
                        Button("Keep for later", action: leaveForLater)
                        Button("Discard workout", role: .destructive, action: discard)
                        Button("Keep going", role: .cancel) {}
                    } message: {
                        Text(leaveMessage)
                    }
            }
            ToolbarItem(placement: .principal) {
                Text(workout.name)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Finish") { confirmsFinish = true }
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.accent)
                    .confirmationDialog(finishTitle, isPresented: $confirmsFinish, titleVisibility: .visible) {
                        if workout.completedSets.isEmpty {
                            Button("Discard workout", role: .destructive, action: discard)
                        } else {
                            Button("Finish and save", action: finish)
                        }
                        Button("Keep going", role: .cancel) {}
                    } message: {
                        Text(finishMessage(records: records.count))
                    }
            }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Next") { advance(in: fields) }
                    .disabled(next(after: focus, in: fields) == nil)
                Button("Done") { focus = nil }
                    .bold()
            }
        }
        .sheet(isPresented: $showsPicker) {
            ExercisePickerView(excluded: []) { ids in
                WorkoutActions.addExercises(ids, to: workout, history: history, in: context)
            }
        }
        .confirmationDialog(removal?.title ?? "", isPresented: $confirmsRemoval, titleVisibility: .visible, presenting: removal) { pending in
            Button(pending.confirmTitle, role: .destructive) { confirmRemoval(pending) }
            Button("Keep it", role: .cancel) {}
        } message: { pending in
            Text(pending.message)
        }
        .alert("The workout was not saved", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your checked sets are still here. Tap Finish to try again; if it keeps failing, restart the app and resume it from Home.")
        }
        .sensoryFeedback(trigger: commit) { _, new in
            new?.isRecord == true ? .success : .impact(weight: .heavy)
        }
        .sensoryFeedback(.selection, trigger: uncheckTicks)
        .sensoryFeedback(.success, trigger: timer.finishCount)
        .sensoryFeedback(.success, trigger: finishTicks)
    }

    // MARK: Copy for the dialogs

    private var leaveMessage: String {
        let checked = workout.completedSets.count
        guard checked > 0 else {
            return "Nothing is checked off yet. Keep it for later and resume it from Home, or discard it."
        }
        return "\(Formats.count(checked, "checked set")) stay with it. Resume it from Home and finish to save them to History. Discard deletes them."
    }

    private var finishTitle: String {
        workout.completedSets.isEmpty ? "No sets checked off" : "Finish workout?"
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
        withAnimation(Motion.panel) { timer.start(seconds: model.restSeconds) }
    }

    private func addSet(to group: ExerciseGroup) {
        WorkoutActions.addSet(to: workout, exerciseID: group.exerciseID, position: group.position, number: group.sets.count + 1, in: context)
        try? context.save()
    }

    /// Removes at once when nothing checked would go; otherwise asks first.
    private func removeLastSet(of group: ExerciseGroup, name: String) {
        guard group.sets.count > 1, let last = group.sets.last else { return }
        if last.completed {
            ask(PendingRemoval(kind: .lastSet, group: group, exerciseName: name))
        } else {
            WorkoutActions.removeSet(last, in: context)
        }
    }

    private func removeExercise(_ group: ExerciseGroup, name: String) {
        if group.sets.contains(where: \.completed) {
            ask(PendingRemoval(kind: .exercise, group: group, exerciseName: name))
        } else {
            WorkoutActions.removeExercise(at: group.position, from: workout, in: context)
        }
    }

    private func ask(_ pending: PendingRemoval) {
        removal = pending
        confirmsRemoval = true
    }

    private func confirmRemoval(_ pending: PendingRemoval) {
        focus = nil
        switch pending.kind {
        case .exercise:
            WorkoutActions.removeExercise(at: pending.group.position, from: workout, in: context)
        case .lastSet:
            if let last = pending.group.sets.last { WorkoutActions.removeSet(last, in: context) }
        }
        removal = nil
    }

    // MARK: Keyboard

    private func next(after field: SetField?, in fields: [SetField]) -> SetField? {
        guard let field, let position = fields.firstIndex(of: field), position + 1 < fields.count else { return nil }
        return fields[position + 1]
    }

    private func advance(in fields: [SetField]) {
        pendingFocus = next(after: focus, in: fields)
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
        withAnimation(Motion.panel) { timer.skip() }
    }

    /// Sleeps until the rest is over, shows "Go" for a moment, then lets the panel go. A rest that ran
    /// out while the app was away closes without the "Go" moment.
    private func waitForRest() async {
        guard let endsAt = timer.endsAt, !timer.isDone else { return }
        let wait = endsAt.timeIntervalSinceNow
        if wait > 0 {
            try? await Task.sleep(for: .seconds(wait))
        }
        guard !Task.isCancelled, timer.endsAt == endsAt else { return }
        if -endsAt.timeIntervalSinceNow > Motion.restStale {
            skipRest()
            return
        }
        timer.markDone()
        try? await Task.sleep(for: Motion.restDoneHold)
        guard !Task.isCancelled, timer.endsAt == endsAt else { return }
        skipRest()
    }

    /// Back from the background: the clock is wall-clock, so only a rest that is long over needs closing.
    private func settleStaleRest() {
        guard let endsAt = timer.endsAt, -endsAt.timeIntervalSinceNow > Motion.restStale else { return }
        skipRest()
    }

    // MARK: Leaving

    private func finish() {
        guard !workout.completedSets.isEmpty else { return }
        focus = nil
        guard WorkoutActions.finish(workout, history: history, in: context) else {
            saveFailed = true
            return
        }
        timer.skip()
        finishTicks += 1
        onFinish(workout)
    }

    /// Closes the cover; the workout stays open in SwiftData and the rest timer keeps running.
    private func leaveForLater() {
        focus = nil
        dismiss()
    }

    /// Closes the cover first, then deletes, so nothing on screen reads a deleted workout.
    private func discard() {
        let doomed = workout
        focus = nil
        timer.skip()
        dismiss()
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            WorkoutActions.delete(doomed, in: context)
        }
    }
}
