import SwiftUI

/// "This week", how many of the seven days reached the goal, the week's glasses on the sill, and
/// one line saying what a full glass means.
struct WeekSection: View {
    let stats: HydrationStats
    let unit: VolumeUnit

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            SectionHeader(
                title: "This week",
                detail: "\(stats.weekReachedCount) of 7 days on goal",
                detailIsAccent: stats.weekReachedCount == 7
            )
            WeekSill(week: stats.week, today: stats.today, unit: unit)
            Text("A full glass is that day's goal")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
    }
}
