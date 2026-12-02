import SwiftUI

/// Streak, goal days and the daily average, as three figures side by side on the page; stacked when
/// the text is too large for three columns.
struct HistoryFigures: View {
    let stats: HydrationStats
    let unit: VolumeUnit

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.md))
        layout {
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
