import SwiftUI

/// A finish screen: Biscuit on a soft floor, a heading, a line and one button, with optional confetti.
struct CelebrationPage: View {
    let pose: MascotPose
    let title: String
    let message: String
    let button: String
    var showsConfetti = false
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var landed = false
    @State private var hops = false

    var body: some View {
        ZStack {
            if showsConfetti { ConfettiView() }
            VStack(spacing: Theme.Spacing.xl) {
                Spacer()
                Mascot(pose: pose, size: Theme.Size.heroArt)
                    // Biscuit jumps in, then keeps a small happy hop, so the finish is not a still.
                    .scaleEffect(landed ? 1 : 0.55, anchor: .bottom)
                    .offset(y: hops ? -10 : 0)
                    .opacity(landed ? 1 : 0)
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
        .onAppear {
            guard !reduceMotion else {
                landed = true
                return
            }
            withAnimation(.spring(duration: 0.6, bounce: 0.5)) { landed = true }
            withAnimation(.easeInOut(duration: 0.55).delay(0.6).repeatForever(autoreverses: true)) { hops = true }
        }
        .sensoryFeedback(.success, trigger: landed)
    }
}
