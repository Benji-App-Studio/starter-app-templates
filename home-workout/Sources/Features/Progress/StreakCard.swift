import SwiftUI

/// The streak in days, the best streak, and this month's hearts.
struct StreakCard: View {
    let streak: Streak
    let onInfo: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Side by side normally; at accessibility sizes each part gets the full width, so no word breaks.
        let isLarge = typeSize.isAccessibilitySize
        let top = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .center, spacing: Theme.Spacing.md))
        let bottom = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            top {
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
                if !isLarge { Spacer() }
                VStack(alignment: isLarge ? .leading : .trailing, spacing: Theme.Spacing.xxs) {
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
            bottom {
                HeartsView(hearts: streak.hearts)
                Text("left this month")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                if !isLarge { Spacer(minLength: 0) }
                Button(action: onInfo) {
                    Image(systemName: "info.circle")
                        .font(.body.weight(.semibold))
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget, alignment: .trailing)
                        .contentShape(.rect)
                }
                .accessibilityLabel("How hearts work")
            }
        }
        .card()
        .animation(Motion.value, value: streak)
    }
}
