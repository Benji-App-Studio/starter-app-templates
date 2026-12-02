import SwiftUI

/// The elevated hero, read like a trailhead board: the ring filling toward the next milestone with
/// the time free inside it, then the next marker and the route of all ten. Before the counter starts
/// it shows the same board waiting at 0, with the first marker ahead.
struct CounterPanel: View {
    /// Nil until the counter has started.
    let startedAt: Date?
    let elapsed: TimeInterval
    let habit: Habit

    private var milestone: MilestoneProgress {
        let origin = startedAt ?? .distantPast
        return MilestoneProgress(startedAt: origin, now: origin.addingTimeInterval(elapsed))
    }

    var body: some View {
        let milestone = milestone
        VStack(spacing: Theme.Spacing.lg) {
            CounterRing(progress: startedAt == nil ? 0 : milestone.progress) {
                TimeFreeCounter(elapsed: elapsed)
                    .padding(Theme.Spacing.xl)
            }
            .frame(maxWidth: Theme.Size.heroMax)
            Rectangle()
                .fill(Theme.hairline)
                .frame(height: Theme.Stroke.hairline)
            NextMilestoneRow(progress: milestone, isStarted: startedAt != nil)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.panel)
        .elevated()
        // One element whose words change at most once a minute, so VoiceOver never reads a ticking
        // clock. The start date is in the masthead above, so it is not repeated here.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(habit.freeLabel) counter")
        .accessibilityValue(spokenValue)
    }

    private var spokenValue: String {
        guard let startedAt else {
            let first = Milestone.all.first?.title ?? ""
            return "Not started. First marker, \(first)."
        }
        let minutes = (elapsed / DurationParts.minute).rounded(.down) * DurationParts.minute
        let milestone = MilestoneProgress(startedAt: startedAt, now: startedAt.addingTimeInterval(minutes))
        let reached = "\(milestone.reached.count) of \(Milestone.all.count) markers reached."
        guard let next = milestone.next else {
            return "\(DurationText.long(minutes)). Every marker reached."
        }
        return "\(DurationText.long(minutes)). \(reached) Next, \(next.title), in \(DurationText.long(milestone.remaining))."
    }
}
