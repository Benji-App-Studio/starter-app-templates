import SwiftData
import SwiftUI

/// The full-screen cover for a session: the live table while the workout is open, then the saved
/// workout once it is finished. Exercise history and past workouts push inside it.
struct WorkoutCover: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Workout> { $0.finishedAt == nil }, sort: \Workout.startedAt, order: .reverse)
    private var open: [Workout]
    @State private var finished: Workout?

    var body: some View {
        NavigationStack {
            ZStack {
                if let finished {
                    WorkoutDetailView(workout: finished, celebrate: true)
                        .transition(.opacity)
                } else if let workout = open.first {
                    ActiveWorkoutView(workout: workout) { done in
                        withAnimation(Motion.screen) { finished = done }
                    }
                    .transition(.opacity)
                } else {
                    Theme.background
                        .ignoresSafeArea()
                        .task(closeIfNothingOpen)
                }
            }
            .navigationDestination(for: ExerciseRoute.self) { route in
                ExerciseDetailView(exerciseID: route.exerciseID)
            }
            .navigationDestination(for: Workout.self) { workout in
                WorkoutDetailView(workout: workout)
            }
        }
        .tint(Theme.accent)
    }

    /// Nothing to show, e.g. the workout was discarded elsewhere. Waits a moment first, so a workout
    /// that was just started has time to arrive from the store.
    private func closeIfNothingOpen() async {
        try? await Task.sleep(for: Motion.coverSettle)
        guard !Task.isCancelled, open.isEmpty, finished == nil else { return }
        dismiss()
    }
}
