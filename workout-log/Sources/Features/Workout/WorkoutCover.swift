import SwiftData
import SwiftUI

/// The full-screen cover for a session: the live log while the workout is open, then the finish
/// summary once it is saved. Exercises push inside it.
struct WorkoutCover: View {
    @Environment(Navigator.self) private var navigator
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Workout> { $0.finishedAt == nil }, sort: \Workout.startedAt, order: .reverse)
    private var open: [Workout]
    @Query(filter: #Predicate<Workout> { $0.finishedAt != nil }) private var finished: [Workout]

    var body: some View {
        NavigationStack {
            ZStack {
                if let done = finished.first(where: { $0.persistentModelID == navigator.finishedWorkoutID }) {
                    FinishSummaryView(workout: done, onContinue: close)
                        .transition(.opacity)
                } else if let workout = open.first {
                    ActiveWorkoutView(workout: workout) { done in
                        withAnimation(Motion.screen) { navigator.finishedWorkoutID = done.persistentModelID }
                    }
                    .transition(.opacity)
                } else {
                    Theme.background
                        .ignoresSafeArea()
                        .task(closeIfNothingOpen)
                }
            }
        }
        .tint(Theme.accent)
    }

    private func close() {
        navigator.finishedWorkoutID = nil
        dismiss()
    }

    /// Nothing to show, e.g. the workout was discarded elsewhere. Waits a moment first, so a workout
    /// that was just started has time to arrive from the store.
    private func closeIfNothingOpen() async {
        try? await Task.sleep(for: Motion.coverSettle)
        guard !Task.isCancelled, open.isEmpty, navigator.finishedWorkoutID == nil else { return }
        dismiss()
    }
}
