import SwiftUI

/// "Today": the goal dots filling, what that adds up to, and the streak on the right.
struct TodayLine: View {
    let today: DailyTotal
    let goal: Int
    let streak: Int

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Today")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                HStack(spacing: Theme.Spacing.xs) {
                    GoalDots(goal: goal, done: today.sessions)
                    Text("\(today.sessions) of \(goal), \(TimeFormat.minutes(today.minutes))")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                        .lineLimit(1)
                        .contentTransition(.numericText(value: Double(today.sessions)))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Label(streak == 1 ? "1 day" : "\(streak) days", systemImage: "flame")
                .font(Theme.Typeface.subheadline.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(streak > 0 ? Theme.accent : Theme.secondary)
                .lineLimit(1)
                .fixedSize()
                .accessibilityLabel(streak == 1 ? "Streak, 1 day" : "Streak, \(streak) days")
        }
    }
}
