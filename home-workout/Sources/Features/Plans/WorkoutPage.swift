import SwiftData
import SwiftUI

/// The page of the workout with this id. For one of your own it also gives the workout to edit.
struct WorkoutPage: View {
    let id: String
    @Query private var own: [OwnWorkout]

    var body: some View {
        // Empty for the moment between deleting an own workout and leaving its page.
        if let workout = Workout.with(id: id, own: own) {
            WorkoutDetailView(workout: workout, own: own.first { $0.workout.id == id })
        }
    }
}
