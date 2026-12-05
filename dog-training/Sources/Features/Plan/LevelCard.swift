import SwiftUI

/// The card above the path: the level with its progress bar, and today's goal as a count.
struct LevelCard: View {
    let level: Int
    let levelProgress: Double
    let doneToday: Int
    let dailyGoal: Int

    private var goalReached: Bool { doneToday >= dailyGoal }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Level \(level)")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.onCaramel)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.caramel, in: .capsule)
                    .contentTransition(.numericText(value: Double(level)))
                ProgressBar(value: levelProgress, fill: Theme.caramel)
            }
            VStack(spacing: Theme.Spacing.xxs) {
                Image(systemName: goalReached ? "checkmark.seal.fill" : "target")
                    .font(.title2)
                    .foregroundStyle(goalReached ? Theme.mint : Theme.accent)
                    .contentTransition(.symbolEffect(.replace))
                Text("\(min(doneToday, dailyGoal))/\(dailyGoal)")
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: Double(doneToday)))
                Text("today")
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.muted)
            }
            .frame(minWidth: Theme.Size.thumb)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Today's goal")
            .accessibilityValue("\(min(doneToday, dailyGoal)) of \(dailyGoal) steps")
        }
        .card()
        .animation(Motion.value, value: doneToday)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
