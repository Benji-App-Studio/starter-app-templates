import SwiftUI

/// Days in a row with the goal met. Opens History.
struct StreakBadge: View {
    let days: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                Text(days.formatted())
                    .font(Theme.Typeface.caption2)
                    .monospacedDigit()
                    .foregroundStyle(days > 0 ? Theme.coral : Theme.accent)
                    .frame(minWidth: 22, minHeight: 22)
                    .background(.white, in: .circle)
                Text(days == 1 ? "day" : "days")
                    .font(Theme.Typeface.caption2)
                    .foregroundStyle(.white)
            }
            .padding(.leading, 6)
            .padding(.trailing, Theme.Spacing.sm)
            .frame(height: Theme.Size.streakBadge)
            .background(days > 0 ? Theme.coral : Theme.accent, in: .capsule)
            .frame(minHeight: Theme.Size.hit)
            .contentShape(.rect)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(days) day streak")
        .accessibilityHint("Opens your history")
    }
}
