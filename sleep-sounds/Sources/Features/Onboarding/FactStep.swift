import SwiftUI

/// "Did you know?": one fact on a card, with Dozy holding a lantern.
struct FactStep: View {
    let step: OnboardingStep

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(decorative: "dozy-lantern")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.mascot * 0.8, maxHeight: Theme.Size.mascot * 0.8)
                .accessibilityHidden(true)
            StepHeader(step: step, alignment: .center)
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.sheet))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.sheet)
                .strokeBorder(Theme.skyStroke, lineWidth: Theme.Stroke.hairline)
        }
        .padding(.top, Theme.Spacing.xl)
    }
}
