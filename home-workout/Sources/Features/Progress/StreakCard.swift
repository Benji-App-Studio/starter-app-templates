import SwiftUI

/// The streak in days, the best streak, and this month's hearts.
struct StreakCard: View {
    let streak: Streak
    let onInfo: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                Image(decorative: "badge-streak")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(streak.days)")
                        .font(Theme.Typeface.timer)
                        .foregroundStyle(Theme.accent)
                        .contentTransition(.numericText())
                        .minimumScaleFactor(0.6)
                    Text("day streak")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                    Text("Best")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                    Text("\(streak.best)")
                        .font(Theme.Typeface.stat)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(streak.days) day streak. Best \(streak.best).")
            HStack(spacing: Theme.Spacing.sm) {
                HeartsView(hearts: streak.hearts)
                Text("left this month")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                Spacer(minLength: 0)
                Button(action: onInfo) {
                    Image(systemName: "info.circle")
                        .font(.body.weight(.semibold))
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                }
                .accessibilityLabel("How hearts work")
            }
        }
        .card(padding: Theme.Spacing.lg)
        .animation(Motion.value, value: streak)
    }
}
