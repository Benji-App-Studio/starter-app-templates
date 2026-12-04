import SwiftUI

/// The first page: Kip waving, the app's name as a wordmark, the tagline and a row of lifters.
struct WelcomeStep: View {
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Mascot(pose: .wave, size: Theme.Size.mascotLarge, breathes: true)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(AppConfig.name.uppercased())
                        .font(Theme.Typeface.splash)
                        .foregroundStyle(Theme.accent)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.number)
                        .accessibilityAddTraits(.isHeader)
                    Text(OnboardingConfig.tagline)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                }
                HStack(alignment: .bottom, spacing: Theme.Spacing.sm) {
                    ForEach(1...5, id: \.self) { index in
                        let size = index == 3 ? Theme.Size.welcomeAvatarCenter : Theme.Size.welcomeAvatar
                        Image("avatar-\(index)")
                            .resizable()
                            .scaledToFit()
                            .frame(width: size, height: size)
                            .opacity(index == 3 ? 1 : Theme.Opacity.done)
                    }
                }
                .accessibilityHidden(true)
            }
            .padding(Theme.Spacing.gutter)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollIndicators(.hidden)
    }
}
