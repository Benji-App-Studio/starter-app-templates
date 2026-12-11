import SwiftUI

/// Step one: Pip waves, the app says what it is, and three true facts sit between laurels.
struct WelcomeStep: View {
    let onStart: () -> Void

    var body: some View {
        FillingScroll {
            content
        }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: 0)
            Mascot(pose: .wave, size: Theme.Size.heroArt)
                .modifier(BreathingEffect())
            Text(OnboardingConfig.welcomeTitle)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                ForEach(OnboardingConfig.welcomeFacts, id: \.text) { fact in
                    VStack(spacing: Theme.Spacing.xs) {
                        HStack(spacing: 2) {
                            Image(systemName: "laurel.leading")
                            Image(systemName: fact.symbol)
                                .font(.title3)
                            Image(systemName: "laurel.trailing")
                        }
                        .foregroundStyle(Theme.gold)
                        Text(fact.text)
                            .font(Theme.Typeface.small.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .combine)
                }
            }
            Spacer(minLength: 0)
            PrimaryButton(title: "Get started", action: onStart)
                .accessibilityIdentifier("onboarding-start")
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.sm)
    }
}
