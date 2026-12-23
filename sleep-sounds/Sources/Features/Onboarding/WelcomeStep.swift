import SwiftUI

/// The first page: Dozy on the moon, "Welcome" and one light line under it.
struct WelcomeStep: View {
    let step: OnboardingStep
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.section) {
            Image(decorative: "dozy-welcome")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.mascot, maxHeight: Theme.Size.mascot)
                // A slow breath while the page waits; still with Reduce Motion.
                .phaseAnimator(reduceMotion ? [false] : [false, true]) { content, inhale in
                    content.scaleEffect(inhale ? Motion.breathScale : 1, anchor: .bottom)
                } animation: { _ in Motion.breath }
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.lg) {
                Text(step.title)
                    .font(Theme.Typeface.hero)
                    .foregroundStyle(Theme.onSky)
                    .accessibilityAddTraits(.isHeader)
                Text(step.body)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.onSky.opacity(0.85))
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.hero)
    }
}
