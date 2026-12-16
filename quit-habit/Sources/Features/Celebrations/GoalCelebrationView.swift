import SwiftUI

/// "Goal achieved!" with the "+50" points and Next.
struct GoalCelebrationView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let goal: Goal
    let onClose: () -> Void
    @State private var shown = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            // Fits as it is, or scrolls above Next at the largest text sizes instead of being cut off.
            ViewThatFits(in: .vertical) {
                story
                ScrollView { story }
                    .scrollBounceBehavior(.basedOnSize)
            }
            Button("Next", action: onClose)
                .font(Theme.Typeface.flowButton)
                .foregroundStyle(Theme.onCelebration)
                .padding(.horizontal, Theme.Spacing.xl)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(PressStyle())
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
        .background { CelebrationBackground() }
        .sensoryFeedback(.success, trigger: shown)
        .onAppear(perform: reveal)
    }

    private var story: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: 0)
            Text("Goal achieved! What progress!")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.onCelebration)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Theme.Spacing.md) {
                Image(systemName: goal.category.symbol)
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundStyle(goal.category.tint)
                    .frame(width: Theme.Size.trophy, height: Theme.Size.trophy)
                    .background(goal.category.tint.opacity(0.18), in: .circle)
                    .accessibilityHidden(true)
                Text(goal.category.title)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(goal.category.tint)
                Text(goal.title(currencyCode: model.profile.currencyCode))
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Label("+\(ProgramConfig.pointsPerGoal)", systemImage: "bolt.fill")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.onSun)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.sun, in: .capsule)
                    .accessibilityLabel("\(ProgramConfig.pointsPerGoal) points")
            }
            .padding(Theme.Spacing.xl)
            .frame(maxWidth: .infinity)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .scaleEffect(shown || reduceMotion ? 1 : 0.92)
            .opacity(shown ? 1 : 0)
            Spacer(minLength: 0)
        }
    }

    private func reveal() {
        withAnimation(Motion.reduced(Motion.reveal, reduceMotion: reduceMotion)) {
            shown = true
        }
    }
}
