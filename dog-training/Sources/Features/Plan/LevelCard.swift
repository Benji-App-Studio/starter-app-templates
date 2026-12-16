import SwiftUI

/// The card above the path: "Level n" centred over a thick caramel bar, and today's goal as a
/// pill under it ("1/2 today", a seal once it is reached).
struct LevelCard: View {
    let level: Int
    let levelProgress: Double
    let doneToday: Int
    let dailyGoal: Int

    private var goalReached: Bool { doneToday >= dailyGoal }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("Level \(level)")
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: Double(level)))
                .accessibilityAddTraits(.isHeader)
            ProgressBar(value: levelProgress, fill: Theme.caramel, height: Theme.Size.levelBar)
                .accessibilityLabel("Level progress")
            Label {
                Text("\(min(doneToday, dailyGoal))/\(dailyGoal) today")
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(doneToday)))
            } icon: {
                Image(systemName: goalReached ? "checkmark.seal.fill" : "target")
                    .foregroundStyle(goalReached ? Theme.mint : Theme.accent)
                    .contentTransition(.symbolEffect(.replace))
            }
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xxs + 2)
            .background(goalReached ? Theme.mintSoft : Theme.well, in: .capsule)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Today's goal")
            .accessibilityValue("\(min(doneToday, dailyGoal)) of \(dailyGoal) steps")
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.lg)
        .motion(Motion.value, value: doneToday)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
