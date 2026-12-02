import SwiftUI

/// The next marker, the time to it, and the route of all ten under them. The time moves under the
/// title when both no longer fit on one line. Sits inside the counter panel, which speaks for it.
struct NextMilestoneRow: View {
    let progress: MilestoneProgress
    var isStarted = true

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    NextMilestoneTitle(next: progress.next, isStarted: isStarted)
                    Spacer(minLength: Theme.Spacing.xs)
                    NextMilestoneRemaining(progress: progress, isStarted: isStarted)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    NextMilestoneTitle(next: progress.next, isStarted: isStarted)
                    NextMilestoneRemaining(progress: progress, isStarted: isStarted)
                }
            }
            TrailRoute(progress: progress, isStarted: isStarted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
