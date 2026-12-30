import SwiftUI

/// "Create your space": the welcome scene, up under the status bar and fading into the page, and
/// the start button. There is no account screen; the profile stays on this device.
struct WelcomeStep: View {
    let next: () -> Void

    var body: some View {
        OnboardingPage(button: OnboardingConfig.welcomeButton, hero: "welcome-scene",
                       footer: Text("By continuing you agree to our [Privacy Policy](\(AppConfig.privacyURL.absoluteString)) and [Terms of Use](\(AppConfig.termsURL.absoluteString))."),
                       action: next) {
            OnboardingTitle(title: OnboardingConfig.welcomeTitle, message: OnboardingConfig.welcomeBody, messageIsInk: true)
                .padding(.horizontal, Theme.Spacing.md)
        }
    }
}
