import SwiftUI

/// Soft accent rays behind a hero (the realistic target, an avatar), still under Reduce Motion.
struct RayBurst: View {
    var tint: Color = Theme.accent
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var turn = false

    var body: some View {
        LightRays()
            .fill(tint.opacity(Theme.Opacity.tint))
            .frame(width: Theme.Size.rayBurst, height: Theme.Size.rayBurst)
            .mask(RadialGradient(colors: [.black, .clear], center: .center, startRadius: 0,
                                 endRadius: Theme.Size.rayBurst / 2))
            .rotationEffect(.degrees(turn ? Motion.raysAngle : 0))
            .accessibilityHidden(true)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(Motion.raysTurn.repeatForever(autoreverses: false)) { turn = true }
            }
    }
}
