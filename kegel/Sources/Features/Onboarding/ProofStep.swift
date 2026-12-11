import SwiftUI

/// Step 4, the first value page: what the plan is and why it works.
struct ProofStep: View {
    let onContinue: () -> Void

    var body: some View {
        StepScaffold(buttonTitle: "Continue", onButton: onContinue) {
            ArtPlate(name: "artStanding", height: Theme.Size.heroArt + Theme.Spacing.section)
            StepHeader(title: OnboardingConfig.proofTitle, subtitle: OnboardingConfig.proofBody)
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(OnboardingConfig.proofPoints, id: \.1) { point in
                    Label {
                        Text(point.1)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                    } icon: {
                        Image(systemName: point.0)
                            .foregroundStyle(Theme.accent)
                    }
                }
            }
            .card()
        }
    }
}
