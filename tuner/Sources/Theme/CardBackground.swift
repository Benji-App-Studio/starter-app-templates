import SwiftUI

/// The graphite card every block on the tabs sits on.
struct CardBackground: ViewModifier {
    var padding: CGFloat = Theme.Spacing.md
    var fill: Color = Theme.surface

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: .rect(cornerRadius: Theme.Radius.card))
    }
}

extension View {
    func card(padding: CGFloat = Theme.Spacing.md, fill: Color = Theme.surface) -> some View {
        modifier(CardBackground(padding: padding, fill: fill))
    }

    /// The neon glow behind lit parts: the needle, the in-tune ring, the beat.
    func neonGlow(_ color: Color, radius: CGFloat = Theme.glowRadius, isOn: Bool = true) -> some View {
        shadow(color: color.opacity(isOn ? 0.75 : 0), radius: isOn ? radius : 0)
    }
}
