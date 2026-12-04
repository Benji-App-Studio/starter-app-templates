import SwiftUI

/// The full-bleed violet backdrop of celebrations and the paywall, with soft light rays behind the
/// centre that turn slowly (still under Reduce Motion).
struct HeroBackdrop: View {
    var showsRays = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var turn = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Theme.heroTop, Theme.heroBottom], startPoint: .top, endPoint: .bottom)
            if showsRays {
                LightRays()
                    .fill(Theme.onHero.opacity(0.06))
                    .rotationEffect(.degrees(turn ? 20 : 0))
                    .scaleEffect(1.6)
                    .offset(y: -Theme.Spacing.section * 3)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .onAppear {
            guard showsRays, !reduceMotion else { return }
            withAnimation(.linear(duration: 40).repeatForever(autoreverses: false)) { turn = true }
        }
    }
}
