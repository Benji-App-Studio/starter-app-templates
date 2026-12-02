import SwiftUI

/// The elevated hero: the ring filling toward the next milestone with the time free inside it.
struct CounterPanel: View {
    let startedAt: Date
    let elapsed: TimeInterval
    let progress: Double
    let habit: Habit

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text("Since \(startedAt, format: .dateTime.month(.abbreviated).day().hour().minute())")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            CounterRing(progress: progress) {
                TimeFreeCounter(elapsed: elapsed, label: habit.freeLabel)
                    .padding(Theme.Spacing.xl)
            }
            .frame(maxWidth: Theme.Size.heroMax)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.panel)
        .elevated()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(habit.freeLabel) for \(DurationText.long(elapsed))")
        .accessibilityValue("\(Int((progress * 100).rounded())) percent of the way to the next milestone")
    }
}
