import SwiftUI

/// Three numbers: the current streak (gold while it runs), the longest, and fasts that reached
/// their goal. Before the first finished fast they print as dashes, so the row keeps its shape.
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
            if totals.count == 0 {
                HistoryStat(value: "–", label: "day streak", spoken: "No streak yet")
                HistoryStat(value: "–", label: "longest", spoken: "No longest streak yet")
                HistoryStat(value: "–", label: "reached the goal", spoken: "No fasts finished yet")
            } else {
                HistoryStat(value: "\(streaks.current)", label: "day streak", highlighted: streaks.current > 0)
                HistoryStat(value: "\(streaks.longest)", label: "longest")
                HistoryStat(value: "\(totals.completed)", label: "of \(totals.count) reached the goal")
            }
        }
    }
}
