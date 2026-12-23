import SwiftUI

/// A finish screen: Biscuit on a soft floor, a heading, a line and one button, with optional confetti.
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
                    .background(alignment: .bottom) {
                        // A soft floor under Biscuit's feet.
                        Ellipse()
                            .fill(Theme.hero)
                            .frame(width: Theme.Size.heroArt * 1.1, height: Theme.Size.heroArt * 0.18)
                            .offset(y: Theme.Spacing.xs)
                            .accessibilityHidden(true)
                    }
                VStack(spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(message)
                        .font(Theme.Typeface.title3)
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
