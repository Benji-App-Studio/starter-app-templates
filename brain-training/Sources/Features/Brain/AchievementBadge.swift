import SwiftUI

/// A badge in the grid: coloured when earned, a grey outline when not.
struct AchievementBadge: View {
    let achievement: Achievement
    let isUnlocked: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: isUnlocked ? achievement.symbol : "lock.fill")
                .font(.title3.weight(.semibold))
                .foregroundStyle(isUnlocked ? .white : Theme.muted)
                .frame(width: Theme.Size.badge, height: Theme.Size.badge)
                .background(isUnlocked ? achievement.color : Theme.well, in: .circle)
            Text(achievement.title)
                .font(Theme.Typeface.small.weight(.semibold))
                .foregroundStyle(isUnlocked ? Theme.ink : Theme.muted)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isUnlocked ? "Earned" : "Not earned yet")
    }
}
