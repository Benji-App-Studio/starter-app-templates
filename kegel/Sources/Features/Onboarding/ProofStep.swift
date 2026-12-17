import SwiftUI

/// Step 4, the first value page: three men of different ages, what the plan is and why it works.
struct ProofStep: View {
    let onContinue: () -> Void

    var body: some View {
        StepScaffold(buttonTitle: "Continue", onButton: onContinue) {
            ArtPlate(name: "artTrio", height: Theme.Size.heroArt - Theme.Spacing.lg)
                .overlay(alignment: .bottomLeading) {
                    Text("For men of every age")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.onStage)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.onStage.opacity(0.14), in: .capsule)
                        .padding(Theme.Spacing.md)
                        .dynamicTypeSize(...Theme.illustrationTypeLimit)
                        .accessibilityHidden(true)
                }
            StepHeader(title: OnboardingConfig.proofTitle, subtitle: OnboardingConfig.proofBody)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(OnboardingConfig.proofPoints.enumerated()), id: \.offset) { index, point in
                    HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                        Image(systemName: point.0)
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                            .background(Theme.accentSoft, in: .circle)
                            .accessibilityHidden(true)
                        Text(point.1)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.iconWell, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, Theme.Spacing.sm)
                    if index < OnboardingConfig.proofPoints.count - 1 {
                        Divider().overlay(Theme.hairline)
                            .padding(.leading, Theme.Size.iconWell + Theme.Spacing.sm)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        }
    }
}
