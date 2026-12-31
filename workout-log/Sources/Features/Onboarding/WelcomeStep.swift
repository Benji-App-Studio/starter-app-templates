import SwiftUI

/// The first page: Kip waving, the app's name as a wordmark, the tagline and a row of lifters.
struct WelcomeStep: View {
    var body: some View {
        FilledPage {
            RackStack(alignment: .center, spacing: Theme.Spacing.lg, from: 0) {
                Mascot(pose: .wave, size: Theme.Size.mascotHero)
                    .background { RayBurst() }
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
                    }
                }
                .accessibilityHidden(true)
            }
        }
    }
}
