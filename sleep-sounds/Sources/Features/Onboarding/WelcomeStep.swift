import SwiftUI

/// The first page: Dozy on the moon and a one-line welcome.
struct WelcomeStep: View {
    let step: OnboardingStep

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Image(decorative: "dozy-welcome")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.mascot, maxHeight: Theme.Size.mascot)
                .accessibilityHidden(true)
            StepHeader(step: step, alignment: .center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.hero)
    }
}
