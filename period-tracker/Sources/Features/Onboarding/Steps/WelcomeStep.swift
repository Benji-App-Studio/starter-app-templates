import SwiftUI

/// "Welcome": Posy, a serif headline, what the app does, and one button. The reference's
/// "Sign in" is left out because there are no accounts.
struct WelcomeStep: View {
    let onStart: () -> Void

    var body: some View {
        StepScaffold {
            VStack(spacing: Theme.Spacing.lg) {
                Mascot(pose: .welcome, size: Theme.Size.heroArt)
                    .padding(.top, Theme.Spacing.section)
                Text("Welcome")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("Period predictions, fertile days and symptoms in one calm app. Everything stays on your phone.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Let's start", subtitle: "I'm new here", action: onStart)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
    }
}
