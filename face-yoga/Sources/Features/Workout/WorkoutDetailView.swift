import SwiftUI

/// A routine: what it is, what it does, its moves, and Start Training. A move opens its steps.
struct WorkoutDetailView: View {
    let workout: Workout

    @State private var playing: Workout?
    @State private var shown: Exercise?

    var body: some View {
        DetailPage(title: workout.title, pill: "\(workout.minutes) min", art: workout.art, tint: workout.tint,
                   about: workout.about, benefits: workout.benefits, onStart: { playing = workout }) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("\(workout.exercises.count) Exercises").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
                ForEach(Array(workout.exercises.enumerated()), id: \.offset) { _, exercise in
                    Button { shown = exercise } label: {
                        HStack(spacing: Theme.Spacing.sm) {
                            ArtCircle(name: exercise.art, size: Theme.Size.iconWell, tint: workout.tint)
                            Text(exercise.name)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(exercise.measureLabel)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.muted)
                        }
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityHint("Shows the steps")
                }
            }
        }
        .sheet(item: $shown) { ExerciseInfoSheet(exercise: $0) }
        .fullScreenCover(item: $playing) { PlayerView(workout: $0) }
    }
}
