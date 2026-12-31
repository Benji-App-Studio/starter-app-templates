import SwiftData
import SwiftUI

/// The full-screen cover for a session: the live log while the workout is open, then, behind
/// the shutter, the finish summary once it is saved. Exercises push inside it.
struct WorkoutCover: View {
    @Environment(Navigator.self) private var navigator
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Workout> { $0.finishedAt == nil }, sort: \Workout.startedAt, order: .reverse)
    private var open: [Workout]
    @Query(filter: #Predicate<Workout> { $0.finishedAt != nil }) private var finished: [Workout]

    @Environment(\.modelContext) private var context
    /// Finish was pressed: the shutter comes down, and the workout is saved behind it.
    @State private var isClosing = false
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            ShutterSwitch(value: isClosing || navigator.finishedWorkoutID != nil, onCovered: save) { isDone in
                if isDone, let done = finished.first(where: { $0.persistentModelID == navigator.finishedWorkoutID }) {
                    FinishSummaryView(workout: done, onContinue: close)
                } else if let workout = open.first {
                    ActiveWorkoutView(workout: workout) { isClosing = true }
                } else {
                    Theme.background
                        .ignoresSafeArea()
                        .task(closeIfNothingOpen)
                }
            }
        }
        .tint(Theme.accent)
        .alert("The workout was not saved", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your checked sets are still here. Tap Finish to try again; if it keeps failing, restart the app and resume it from Home.")
        }
    }

    /// Runs behind the shutter: the rows never checked off leave the log here, where nobody sees them go.
    private func save() -> Bool {
        guard isClosing else { return true }
        guard let workout = open.first, WorkoutActions.finish(workout, history: finished, in: context) else {
            isClosing = false
            saveFailed = true
            return false
        }
        navigator.rest.skip()
        navigator.finishedWorkoutID = workout.persistentModelID
        return true
    }

    private func close() {
        navigator.asksForReview = finished.count == AppConfig.reviewAfterWorkouts
        dismiss()
        Task {
            // The summary stays until the cover is gone.
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            navigator.finishedWorkoutID = nil
        }
    }

    /// Nothing to show, e.g. the workout was discarded elsewhere. Waits a moment first, so a workout
    /// that was just started has time to arrive from the store.
    private func closeIfNothingOpen() async {
        try? await Task.sleep(for: Motion.coverSettle)
        guard !Task.isCancelled, open.isEmpty, navigator.finishedWorkoutID == nil else { return }
        dismiss()
    }
}
