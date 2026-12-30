import SwiftUI

/// The cards of the Progress tab on a round-topped sheet that slides over the hills.
struct DashboardSheet: View {
    @Environment(Router.self) private var router

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            VStack(spacing: Theme.Spacing.sm) {
                SnapshotReader(tick: .seconds(5)) { _, snapshot in
                    if let goal = GoalBook.next(in: snapshot) {
                        TrailCard(goal: goal, progress: goal.progress(in: snapshot))
                    }
                }
                PrimaryButton(title: "I feel like smoking", systemImage: "flame", tint: Theme.mint, foreground: Theme.onMint, action: openCraving)
            }
            CheckInSection()
            SnapshotReader { math, _ in
                FiguresCard(math: math)
            }
            SnapshotReader(tick: .seconds(30)) { _, snapshot in
                GoalsSection(snapshot: snapshot)
            }
            ChallengesSection()
            StatsSection()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.section)
        .background(Theme.background, in: UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet))
    }

    private func openCraving() {
        router.open(.craving(overcame: false))
    }
}
