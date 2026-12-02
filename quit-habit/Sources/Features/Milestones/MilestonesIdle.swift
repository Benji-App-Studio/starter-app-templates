import SwiftUI

/// Milestones before the counter starts: all ten markers on the trail, dated as if the run began
/// today and worth what the person's own rates say, with the way to start above them.
struct MilestonesIdle: View {
    @Environment(AppModel.self) private var model
    @State private var today = Date.now

    var body: some View {
        let profile = model.profile
        let habit = profile.habit.habit
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Masthead(title: "Milestones")
                MilestonesAhead(
                    message: "From the first 12 hours to a full year, dated here as if you start today and worth what your own numbers say. They fill in on their own once the counter runs."
                )
                StartCounterButton()
                MilestoneTrail(
                    milestones: Milestone.all,
                    progress: MilestoneProgress(startedAt: today, now: today),
                    startedAt: today,
                    now: today,
                    labels: .planned
                ) { milestone in
                    MilestoneWorth.text(
                        for: milestone,
                        unitsPerDay: Double(profile.unitsPerDay),
                        costPerDay: profile.costPerDay,
                        habit: habit,
                        currency: profile.currency
                    )
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeEffectStyle(.hard, for: .top)
    }
}
