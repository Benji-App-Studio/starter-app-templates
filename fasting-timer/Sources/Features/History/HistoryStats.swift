import SwiftUI

/// Three numbers: the current streak (gold while it runs), the longest, and fasts that reached their goal.
struct HistoryStats: View {
    let streaks: Streaks
    let totals: Totals

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // Three across fits up to the largest standard size; accessibility sizes stack them.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.md))
        layout {
            HistoryStat(value: "\(streaks.current)", label: "day streak", highlighted: streaks.current > 0)
            HistoryStat(value: "\(streaks.longest)", label: "longest")
            HistoryStat(value: "\(totals.completed)", label: "of \(totals.count) reached the goal")
        }
    }
}
