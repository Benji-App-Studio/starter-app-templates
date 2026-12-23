import SwiftUI

/// "Achievement unlocked" with the badge, as a floating banner.
struct AchievementToastView: View {
    let achievement: Achievement

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: achievement.symbol)
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .background(achievement.color, in: .circle)
            VStack(alignment: .leading, spacing: 0) {
                Text("Achievement unlocked")
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                Text(achievement.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .shadow(color: .black.opacity(0.18), radius: 16, y: 6)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isStaticText)
        .accessibilityIdentifier("achievement-toast")
    }
}
