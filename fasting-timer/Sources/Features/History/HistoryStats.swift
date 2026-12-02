import SwiftUI

/// Three numbers: the current streak (gold while it runs), the longest, and fasts that reached their goal.
struct HistoryStats: View {
    let streaks: Streaks
    let totals: Totals

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            HistoryStat(value: "\(streaks.current)", label: "day streak", highlighted: streaks.current > 0)
            HistoryStat(value: "\(streaks.longest)", label: "longest")
            HistoryStat(value: "\(totals.completed)", label: "of \(totals.count) reached the goal")
        }
    }
}
