import SwiftUI

/// The opening page: the headline, three plain facts where the reference shows press logos, and
/// Quill waving beside a stack of books on a little island.
struct WelcomeStep: View {
    let onNext: () -> Void

    var body: some View {
        StepScaffold {
            VStack(spacing: Theme.Spacing.xs) {
                Text(OnboardingConfig.welcomeTitle)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(OnboardingConfig.welcomeBody)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            .padding(.top, Theme.Spacing.section)

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text(OnboardingConfig.welcomeFactsTitle)
                    .font(Theme.Typeface.callout.italic())
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .center)
                ForEach(OnboardingConfig.welcomeFacts, id: \.text) { fact in
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                        Image(systemName: fact.symbol)
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.Size.icon)
                        Text(fact.text)
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .font(Theme.Typeface.callout)
                    .accessibilityElement(children: .combine)
                }
            }
            .card()

            Image(art: .welcomeScene)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.sceneWidth)
                .accessibilityHidden(true)
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
    }
}
