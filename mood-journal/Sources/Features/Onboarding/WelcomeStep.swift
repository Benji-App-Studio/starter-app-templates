import SwiftUI

/// "Create your space": the welcome scene and the start button. Stands in for the reference app's
/// account screen; the profile stays on this device.
struct WelcomeStep: View {
    let next: () -> Void

    var body: some View {
        OnboardingPage(button: OnboardingConfig.welcomeButton, action: next) {
            Image("welcome-scene")
                .resizable()
                .scaledToFit()
                .clipShape(.rect(cornerRadius: Theme.Radius.sheet))
                .accessibilityHidden(true)
            OnboardingTitle(title: OnboardingConfig.welcomeTitle, message: OnboardingConfig.welcomeBody)
            Text("By continuing you agree to our [Privacy Policy](\(AppConfig.privacyURL.absoluteString)) and [Terms of Use](\(AppConfig.termsURL.absoluteString)).")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
    }
}
