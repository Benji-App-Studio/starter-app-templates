import SwiftUI

/// Two figures side by side, no boxes: today's minutes against the goal, and the streak.
struct TodayAndStreak: View {
    let today: DailyTotal
    let goal: Int
    let streak: Int

    var body: some View {
        AdaptiveStack(rowAlignment: .top, rowSpacing: Theme.Spacing.xl, columnSpacing: Theme.Spacing.md) {
            HistoryFigure(
                caption: "Today",
                value: TimeFormat.minutes(today.minutes),
                numericValue: Double(today.minutes),
                detail: "\(today.sessions) of \(goal) sessions"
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
