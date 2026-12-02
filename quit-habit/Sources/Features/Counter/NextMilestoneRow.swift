import SwiftUI

/// The next marker on the trail and how far along the way to it this run is. The time to it moves
/// under the title when both no longer fit on one line.
struct NextMilestoneRow: View {
    let progress: MilestoneProgress

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    NextMilestoneTitle(next: progress.next)
                    Spacer(minLength: Theme.Spacing.xs)
                    NextMilestoneRemaining(progress: progress)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    NextMilestoneTitle(next: progress.next)
                    NextMilestoneRemaining(progress: progress)
                }
            }
            MeterBar(value: progress.progress, tint: Theme.gold)
        }
        .accessibilityElement(children: .combine)
    }
}
