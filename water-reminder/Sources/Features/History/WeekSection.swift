import SwiftUI

/// "This week", how many of the seven days reached the goal, and the chart.
struct WeekSection: View {
    let stats: HydrationStats
    let unit: VolumeUnit

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                Text("This week")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Theme.Spacing.xs)
                Text("\(stats.weekReachedCount) of 7 days on goal")
                    .font(Theme.Typeface.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.secondary)
            }
            WeekChart(week: stats.week, topMl: stats.chartTopMl, unit: unit)
        }
    }
}
