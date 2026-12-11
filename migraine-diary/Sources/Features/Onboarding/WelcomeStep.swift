import SwiftUI

/// The first screen: the character, the name and one promise. No sign-up.
struct WelcomeStep: View {
    let onStart: () -> Void

    var body: some View {
        StepScaffold {
            ArtPlate(name: "pose-welcome", height: Theme.Size.heroArt * 1.4)
                .padding(.top, Theme.Spacing.lg)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text(AppConfig.name)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("A calm diary for headache and migraine days. Log an attack in a few taps, see your own patterns, and bring a clear report to your doctor.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } footer: {
            PrimaryButton(title: "Get started", action: onStart)
            Text("No account needed")
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.faint)
        }
    }
}
