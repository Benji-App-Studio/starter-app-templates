import SwiftUI

struct LastWorkoutCard: View {
    @Environment(Profile.self) private var profile
    let workout: WorkoutRecord?
    let start: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Label("Workouts", systemImage: "figure.walk")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            if let workout {
                NavigationLink {
                    WorkoutDetailView(workout: workout)
                } label: {
                    WorkoutRow(workout: workout)
                }
                .buttonStyle(CardPressStyle())
            } else {
                Text("Record a walk or run with its route, pace and calories.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Button(action: start) {
                Label("Start workout", systemImage: "play.fill")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tap + 4)
                    .background(Theme.accentSoft, in: .capsule)
            }
            .buttonStyle(PressStyle())
        }
        .card()
    }
}
