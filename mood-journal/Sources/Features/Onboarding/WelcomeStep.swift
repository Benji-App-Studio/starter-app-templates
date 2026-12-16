import SwiftUI

/// "Create your space": the welcome scene and the start button. Stands in for the reference app's
/// account screen; the profile stays on this device.
struct WelcomeStep: View {
    let next: () -> Void

    var body: some View {
        OnboardingPage(button: OnboardingConfig.welcomeButton,
                       footer: Text("By continuing you agree to our [Privacy Policy](\(AppConfig.privacyURL.absoluteString)) and [Terms of Use](\(AppConfig.termsURL.absoluteString))."),
                       action: next) {
            Image("welcome-scene")
                .resizable()
                .scaledToFit()
                .padding(.horizontal, -Theme.Spacing.gutter)
                .padding(.top, -Theme.Spacing.lg)
                .accessibilityHidden(true)
            OnboardingTitle(title: OnboardingConfig.welcomeTitle, message: OnboardingConfig.welcomeBody, messageIsInk: true)
                .padding(.horizontal, Theme.Spacing.md)
        }
    }
}
