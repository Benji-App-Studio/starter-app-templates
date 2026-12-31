import SwiftUI

/// "Welcome, name! Your profile is ready." with the avatar picked in onboarding, wearing the Pro ring
/// when it is on.
struct WelcomeNamePage: View {
    @Environment(AppModel.self) private var model

    private var showsRing: Bool { model.entitled && model.proBorder }

    var body: some View {
        FilledPage {
            RackStack(alignment: .center, spacing: Theme.Spacing.lg, from: 0) {
                Image(model.profile.avatarAsset)
                    .resizable()
                    .scaledToFill()
                    .frame(width: Theme.Size.greetingAvatar, height: Theme.Size.greetingAvatar, alignment: .top)
                    .clipShape(.circle)
                    .overlay {
                        Circle().strokeBorder(showsRing ? Theme.gold : Theme.hairline,
                                              lineWidth: showsRing ? Theme.Size.proBorderRing : Theme.Line.hairline)
                    }
                    .overlay(alignment: .bottomTrailing) {
                        Mascot(pose: .wave, size: Theme.Size.mascotSmall)
                            .offset(x: Theme.Spacing.xl)
                    }
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.xs) {
                    Text("Welcome, \(model.profile.displayName)!")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Your profile is ready.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.center)
            }
        }
    }
}
