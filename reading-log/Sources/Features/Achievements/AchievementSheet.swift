import SwiftUI

/// One badge up close: what it is for, when it was unlocked or how far there is to go.
struct AchievementSheet: View {
    let achievement: Achievement
    let unlockedAt: Date?
    let progress: Int
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            BadgeIcon(achievement: achievement, isUnlocked: unlockedAt != nil, size: Theme.Size.smallArt)
                .padding(.top, Theme.Spacing.section)
            Text(achievement.title.uppercased())
                .font(Theme.Typeface.title2)
                .kerning(1)
                .foregroundStyle(Theme.ink)
            if let unlockedAt {
                Text("Achievement unlocked")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.forest)
                Text(achievement.criterion)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                Text("Unlocked on \(unlockedAt.formatted(date: .long, time: .omitted))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            } else {
                Text("\(achievement.criterion) to unlock this achievement")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                if achievement.goal > 1 {
                    Text("\(min(progress, achievement.goal)) of \(achievement.goal)")
                        .font(Theme.Typeface.headline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.accent)
                }
            }
            Spacer(minLength: 0)
            PrimaryButton(title: "OK") { dismiss() }
                .padding(.bottom, Theme.Spacing.sm)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity)
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
    }
}
