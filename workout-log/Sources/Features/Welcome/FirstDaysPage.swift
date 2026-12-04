import SwiftUI

/// "Your first 30 days": four milestones on a timeline, from the first log to a month in.
struct FirstDaysPage: View {
    var body: some View {
        CenteredScrollPage {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Text("Your first 30 days")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 0) {
                    MilestoneRow(
                        symbol: "figure.strengthtraining.traditional",
                        title: "Day 1: Log workouts and meals",
                        detail: "Start the habit by tracking every set and every plate."
                    )
                    MilestoneRow(
                        symbol: "chart.line.uptrend.xyaxis",
                        title: "Day 3: See your trends",
                        detail: "A few days of logs show your targets and how you recover."
                    )
                    MilestoneRow(
                        symbol: "calendar",
                        title: "Day 7: Build momentum",
                        detail: "Ranks, streaks and quests make your progress easy to see."
                    )
                    MilestoneRow(
                        symbol: "flag.fill",
                        title: "Day 30: Look back and plan ahead",
                        detail: "A steady routine, your first records and a stronger you to show for it.",
                        tint: Theme.muted,
                        isLast: true
                    )
                }
            }
        }
    }
}
