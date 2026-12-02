import SwiftUI

/// Two figures side by side, no boxes: today's minutes against the goal, and the streak.
struct TodayAndStreak: View {
    let today: DailyTotal
    let goal: Int
    let streak: Int

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.xl) {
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
