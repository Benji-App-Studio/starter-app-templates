import SwiftUI

/// Streak, goal days and the daily average, as three figures side by side on the page.
struct HistoryFigures: View {
    let stats: HydrationStats
    let unit: VolumeUnit

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            HistoryFigure(
                label: "Streak",
                value: stats.streak.formatted(),
                unit: stats.streak == 1 ? "day" : "days"
            )
            HistoryFigure(
                label: "Goal days",
                value: stats.reachedCount.formatted(),
                unit: "of \(stats.days.count)"
            )
            HistoryFigure(
                label: "Average",
                value: Volume.short(stats.averageMl, in: unit),
                unit: "a day"
            )
        }
    }
}
