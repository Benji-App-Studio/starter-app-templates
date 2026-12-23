import SwiftUI

/// Step 2: four promises, all true for this app: on-device storage, no account, no tracking, no ads.
struct PrivacyStep: View {
    let next: () -> Void

    var body: some View {
        StepLayout(title: OnboardingConfig.privacyTitle) {
            ArtImage("art-privacy", height: Theme.Size.heroArt)
                .frame(maxWidth: .infinity)
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(OnboardingConfig.privacyPoints, id: \.title) { point in
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: point.symbol)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.Size.spot, height: Theme.Size.spot)
                            .background(Theme.accentSoft, in: .circle)
                            .accessibilityHidden(true)
                        Text(point.title)
                            .font(Theme.Typeface.body.weight(.medium))
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(Theme.Spacing.sm)
                    .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
                }
            }
        } actions: {
            PrimaryButton(title: "Continue", action: next)
        }
    }
}
