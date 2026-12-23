import SwiftUI

/// The first screen: the headline, Mira, and Get started with the legal links under it.
struct WelcomeStep: View {
    let title: String
    let subtitle: String
    let onNext: () -> Void

    @Environment(\.openURL) private var openURL

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle) {
            BreathingArt(name: Art.miraWelcome, size: Theme.Size.heroArt, tint: .peach)
                .padding(.top, Theme.Spacing.xl)
        } footer: {
            PrimaryButton(title: "Get started", action: onNext)
            HStack(spacing: Theme.Spacing.xs) {
                LinkButton(title: "Terms") { openURL(AppConfig.termsURL) }
                Text("·").foregroundStyle(Theme.muted)
                LinkButton(title: "Privacy") { openURL(AppConfig.privacyURL) }
            }
        }
        .padding(.top, Theme.Spacing.section)
    }
}
