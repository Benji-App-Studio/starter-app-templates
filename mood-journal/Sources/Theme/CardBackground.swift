import SwiftUI

extension View {
    /// A white (or lifted plum) rounded card with a faint shadow in light mode. The shadow belongs to
    /// the background: on the view it would also fall under each word and button inside.
    func card(padding: CGFloat = Theme.Spacing.md, radius: CGFloat = Theme.Radius.card, fill: Color = Theme.card,
              shadow: ShadowStyle = Theme.Shadow.card) -> some View {
        self
            .padding(padding)
            .background(fill.shadow(shadow), in: .rect(cornerRadius: radius))
    }

    /// The paper background behind a whole screen.
    func paperBackground() -> some View {
        background(Theme.paper.ignoresSafeArea())
    }

    /// A strip of paper over the status bar, for a screen that hides its navigation bar: scrolled
    /// content passes under the strip, not under the clock and the battery.
    func statusBarStrip() -> some View {
        overlay(alignment: .top) {
            GeometryReader { proxy in
                Theme.paper
                    .frame(height: proxy.safeAreaInsets.top)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}
