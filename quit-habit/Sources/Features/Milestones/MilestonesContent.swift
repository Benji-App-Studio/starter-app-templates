import SwiftUI

struct MilestonesContent: View {
    @Environment(AppModel.self) private var model
    let attempt: Attempt
    let now: Date

    var body: some View {
        let progress = MilestoneProgress(startedAt: attempt.startedAt, now: now)
        let habit = model.profile.habit.habit
        let currency = model.profile.currency
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Masthead(title: "Milestones")
                MilestonesHero(
                    reached: progress.reached.count,
                    message: progress.next == nil
                        ? "A full year. Every marker on this trail is yours."
                        : "Each marker is time you kept, and what it kept is under it. They fill in on their own while the counter runs."
                )
                MilestoneTrail(
                    milestones: Milestone.all,
                    progress: progress,
                    startedAt: attempt.startedAt,
                    now: now,
                    labels: .live
                ) { milestone in
                    MilestoneWorth.text(for: milestone, unitsPerDay: attempt.unitsPerDay, costPerDay: attempt.costPerDay, habit: habit, currency: currency)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeEffectStyle(.hard, for: .top)
    }
}
