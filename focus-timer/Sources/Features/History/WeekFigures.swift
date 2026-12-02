import SwiftUI

/// Two figures side by side, no boxes: sessions finished this week, and the streak.
struct WeekFigures: View {
    let sessions: Int
    let streak: Int

    var body: some View {
        AdaptiveStack(rowAlignment: .top, rowSpacing: Theme.Spacing.xl, columnSpacing: Theme.Spacing.md) {
            HistoryFigure(
                caption: "Sessions",
                value: "\(sessions)",
                numericValue: Double(sessions),
                detail: "finished this week"
            )
            HistoryFigure(
                caption: "Streak",
                value: "\(streak)",
                numericValue: Double(streak),
                detail: streak == 1 ? "day in a row" : "days in a row"
            )
        }
    }
}
