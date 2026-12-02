import SwiftUI

struct MilestonesContent: View {
    let startedAt: Date
    let now: Date

    var body: some View {
        let progress = MilestoneProgress(startedAt: startedAt, now: now)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("\(progress.reached.count) of \(Milestone.all.count) reached")
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.accentInk)
                        .monospacedDigit()
                    Text(progress.next == nil
                        ? "A full year. Every marker on this trail is yours."
                        : "Each marker is time you kept. They fill in on their own while the counter runs.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                MilestoneTrail(milestones: Milestone.all, progress: progress, startedAt: startedAt, now: now, labels: .live)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
