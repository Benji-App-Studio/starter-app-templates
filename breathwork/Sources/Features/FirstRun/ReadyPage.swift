import SwiftUI

/// The last page: the breath that was made ready, how long it takes, and when.
struct ReadyPage: View {
    let remindAt: DayTime?
    @Environment(Profile.self) private var profile

    var body: some View {
        @Bindable var profile = profile
        let exercise = profile.dailyExercise
        FirstRunPage(title: "\(exercise.name) is ready", text: exercise.summary) {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                PatternLabels(exercise: exercise)
                Divider()
                Text("How long?").font(Theme.Typeface.headline)
                LengthPicker(minutes: $profile.dailyMinutes)
                if let remindAt {
                    Divider()
                    Label("Every day at \(remindAt.clock)", systemImage: "bell").font(Theme.Typeface.callout)
                }
            }
            .card()
            .unfolds(1)
        }
    }
}
