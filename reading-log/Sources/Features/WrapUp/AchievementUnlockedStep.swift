import SwiftUI

/// "Achievement unlocked": the badge, what it was for and the leaves it paid.
struct AchievementUnlockedStep: View {
    let achievement: Achievement
    let onNext: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        WrapUpScaffold(title: "Achievement unlocked") {
            BadgeIcon(achievement: achievement, isUnlocked: true, size: Theme.Size.smallArt)
                .scaleEffect(shown || reduceMotion ? 1 : 0.7)
                .opacity(shown ? 1 : 0)
            VStack(spacing: Theme.Spacing.xs) {
                Text(achievement.title.uppercased())
                    .font(Theme.Typeface.title2)
                    .kerning(1)
                    .foregroundStyle(Theme.accent)
                Text(achievement.criterion)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            VStack(spacing: Theme.Spacing.xxs) {
                LeafLabel(count: AchievementsConfig.reward, font: Theme.Typeface.stat)
                Text("Leaves earned")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity)
            .card(padding: Theme.Spacing.lg)
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
        .sensoryFeedback(.success, trigger: shown) { _, new in new }
        .onAppear {
            withAnimation(Motion.screen) { shown = true }
        }
    }
}
