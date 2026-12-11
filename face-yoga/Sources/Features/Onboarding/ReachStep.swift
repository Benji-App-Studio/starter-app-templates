import SwiftUI

/// "Your goals are within reach": three profiles labelled Today, Day 7 and Day 21.
struct ReachStep: View {
    let title: String
    let subtitle: String
    let onNext: () -> Void

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle) {
            VStack(spacing: Theme.Spacing.sm) {
                ArtImage(name: Art.reachProfile, label: "Three side profiles of the same face: today, after 7 days and after 21 days")
                    .clipShape(.rect(cornerRadius: Theme.Radius.row))
                HStack {
                    ForEach(OnboardingConfig.reachLabels, id: \.self) { label in
                        Text(label)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity)
                    }
                }
                .accessibilityHidden(true)
                Text(OnboardingConfig.reachBody)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Theme.Spacing.sm)
            }
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
    }
}
