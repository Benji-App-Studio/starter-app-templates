import SwiftUI

/// "This week", how many of the seven days reached the goal, and the chart. The count moves under
/// the title when both do not fit on one line.
struct WeekSection: View {
    let stats: HydrationStats
    let unit: VolumeUnit

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    title
                    Spacer(minLength: Theme.Spacing.xs)
                    count
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    title
                    count
                }
            }
            WeekChart(week: stats.week, topMl: stats.chartTopMl, unit: unit, reachedCount: stats.weekReachedCount)
        }
    }

    private var title: some View {
        Text("This week")
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
            .accessibilityAddTraits(.isHeader)
    }

    private var count: some View {
        Text("\(stats.weekReachedCount) of 7 days on goal")
            .font(Theme.Typeface.subheadline)
            .monospacedDigit()
            .foregroundStyle(Theme.secondary)
    }
}
