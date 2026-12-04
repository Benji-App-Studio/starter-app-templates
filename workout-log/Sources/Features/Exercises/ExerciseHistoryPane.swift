import SwiftUI

/// Every session of the exercise, newest first; each opens its saved workout.
struct ExerciseHistoryPane: View {
    let sessions: [ExerciseSession]
    let workouts: [Workout]
    let units: WeightUnit

    var body: some View {
        if sessions.isEmpty {
            EmptyState(mark: .rack, title: "No sessions yet", message: "Each workout you log this exercise in lands here with its sets.")
        } else {
            VStack(spacing: 0) {
                ForEach(sessions.enumerated(), id: \.element.id) { offset, session in
                    if offset > 0 { TableDivider() }
                    if let workout = workouts.first(where: { $0.persistentModelID == session.workoutID }) {
                        NavigationLink {
                            WorkoutDetailView(workout: workout)
                        } label: {
                            SessionLogRow(session: session, units: units)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
            }
            .cardBackground()
        }
    }
}
