import SwiftUI

/// A finish screen: Biscuit, a heading, a line and one button, with optional confetti.
struct CelebrationPage: View {
    let pose: MascotPose
    let title: String
    let message: String
    let button: String
    var showsConfetti = false
    let action: () -> Void

    var body: some View {
        ZStack {
            if showsConfetti { ConfettiView() }
            VStack(spacing: Theme.Spacing.xl) {
                Spacer()
                Mascot(pose: pose, size: Theme.Size.heroArt)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(message)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.center)
                Spacer()
                PrimaryButton(title: button, action: action)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
    }
}
