import SwiftUI

/// The open workout, tinted amber, with its clock running. Tapping it brings the set table back.
struct ResumeRow: View {
    let workout: Workout
    let action: () -> Void

    private var setsDone: Int { workout.sets.count(where: \.completed) }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("In progress")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                    Text(workout.name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text("\(Formats.count(setsDone, "set")) done, tap to go back")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(timerInterval: workout.startedAt...Date.distantFuture, countsDown: false)
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .fixedSize()
            }
            .padding(Theme.Spacing.md)
            .background(Theme.accentTint, in: .rect(cornerRadius: Theme.Radius.table))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.table)
                    .strokeBorder(Theme.accent, lineWidth: Theme.Line.hairline)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityHint("Opens the workout in progress")
    }
}
