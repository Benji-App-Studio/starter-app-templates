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
                .minimumScaleFactor(Theme.Scale.label)
            CounterRing(progress: progress) {
                TimeFreeCounter(elapsed: elapsed, label: habit.freeLabel)
                    .padding(Theme.Spacing.xl)
            }
            .frame(maxWidth: Theme.Size.heroMax)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.panel)
        .elevated()
        // One element whose words change at most once a minute, so VoiceOver never reads a ticking clock.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(habit.freeLabel) counter")
        .accessibilityValue(spokenValue)
    }

    private var spokenValue: String {
        let minutes = (elapsed / DurationParts.minute).rounded(.down) * DurationParts.minute
        let milestone = MilestoneProgress(startedAt: startedAt, now: startedAt.addingTimeInterval(minutes))
        let since = startedAt.formatted(.dateTime.month(.wide).day().hour().minute())
        guard let next = milestone.next else {
            return "\(DurationText.long(minutes)), since \(since). Every milestone reached."
        }
        return "\(DurationText.long(minutes)), since \(since). \(Int((milestone.progress * 100).rounded(.down))) percent of the way to \(next.title)."
    }
}
