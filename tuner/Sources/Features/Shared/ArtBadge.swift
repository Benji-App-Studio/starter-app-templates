import SwiftUI

/// One of the glossy illustrations (microphone, bell, flame, trophy…) on a dark disc with a soft
/// coloured glow, the big picture at the top of a permission, reminder or result screen.
struct ArtBadge: View {
    let image: String
    var glow: Color = Theme.accent
    var size: CGFloat = Theme.Size.artBadge

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var floating = false

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [glow.opacity(0.28), glow.opacity(0.06), .clear],
                                     center: .center, startRadius: 0, endRadius: size * 0.62))
                .frame(width: size * 1.3, height: size * 1.3)
            Circle()
                .fill(Theme.surface)
                .overlay(Circle().stroke(Theme.hairline, lineWidth: Theme.Stroke.hairline))
                .frame(width: size, height: size)
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: size * 0.66, height: size * 0.66)
                .offset(y: floating ? -Theme.Spacing.xxs : Theme.Spacing.xxs)
        }
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(Motion.breath.repeatForever(autoreverses: true)) { floating = true }
        }
    }
}
