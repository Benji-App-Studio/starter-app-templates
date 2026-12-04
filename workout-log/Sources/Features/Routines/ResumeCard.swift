import SwiftUI

/// On the Tracker while a workout is still open: its name, the running clock and sets checked, and
/// Resume.
struct ResumeCard: View {
    let workout: Workout
    let onResume: () -> Void

    var body: some View {
        Button(action: onResume) {
            HStack(spacing: Theme.Spacing.sm) {
                Mascot(pose: .lift, size: Theme.Size.optionRow)
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text("In progress")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.onAccent)
                    Text(workout.name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.onAccent)
                        .lineLimit(1)
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(timerInterval: workout.startedAt...Date.distantFuture, countsDown: false)
                            .monospacedDigit()
                        Text("· \(workout.completedSets.count)/\(workout.sets.count) sets")
                    }
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.onAccent)
                    .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text("Resume")
                    .textCase(.uppercase)
                    .font(Theme.Typeface.button)
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .frame(minHeight: Theme.Size.tapTarget - Theme.Size.buttonLip)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.button))
            }
            .padding(Theme.Spacing.sm)
            .contentShape(.rect)
        }
        .buttonStyle(RaisedButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Resume \(workout.name), in progress")
    }
}
