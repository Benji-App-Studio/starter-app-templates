import SwiftUI

/// What a badge is for, and when it was earned.
struct AchievementDetailSheet: View {
    let achievement: Achievement
    let unlockedAt: Date?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                Spacer()
                CloseButton { dismiss() }
            }
            AchievementBadge(achievement: achievement, isUnlocked: unlockedAt != nil)
                .scaleEffect(1.4)
                .padding(.vertical, Theme.Spacing.lg)
            Text(achievement.detail)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(unlockedAt.map { "Earned \($0.formatted(date: .abbreviated, time: .omitted))" } ?? "Not earned yet")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(unlockedAt == nil ? Theme.muted : Theme.success)
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.gutter)
        .presentationDetents([.medium])
        .presentationBackground(Theme.background)
    }
}
