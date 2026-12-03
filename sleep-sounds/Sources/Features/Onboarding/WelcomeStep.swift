import SwiftUI

/// The first page: Dozy on the moon and a one-line welcome.
struct WelcomeStep: View {
    let step: OnboardingStep
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Image(decorative: "dozy-welcome")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.mascot, maxHeight: Theme.Size.mascot)
                // A slow breath while the page waits; still with Reduce Motion.
                .phaseAnimator(reduceMotion ? [false] : [false, true]) { content, inhale in
                    content.scaleEffect(inhale ? Motion.breathScale : 1, anchor: .bottom)
                } animation: { _ in Motion.breath }
                .accessibilityHidden(true)
            StepHeader(step: step, alignment: .center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.hero)
    }
}
