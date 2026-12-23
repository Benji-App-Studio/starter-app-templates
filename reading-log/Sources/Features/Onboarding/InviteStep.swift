import SwiftUI

/// The last step: share the app with friends through the system share sheet, or skip.
struct InviteStep: View {
    let onNext: () -> Void

    var body: some View {
        StepScaffold {
            Mascot(pose: .party, size: Theme.Size.heroArt, breathes: true)
                .padding(.top, Theme.Spacing.xl)
            VStack(spacing: Theme.Spacing.sm) {
                Text(OnboardingConfig.inviteTitle)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(OnboardingConfig.inviteBody)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
        } footer: {
            ShareLink(item: OnboardingConfig.inviteMessage) {
                Label("Invite friends", systemImage: "square.and.arrow.up")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity)
                    .frame(height: Theme.Size.primaryButton)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control)
                            .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                    }
            }
            .buttonStyle(PressStyle())
            PrimaryButton(title: "Start reading", action: onNext)
        }
    }
}
