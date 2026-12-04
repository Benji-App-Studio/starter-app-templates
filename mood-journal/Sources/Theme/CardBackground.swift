import SwiftUI

extension View {
    /// A white (or lifted plum) rounded card with a faint shadow in light mode.
    func card(padding: CGFloat = Theme.Spacing.md, radius: CGFloat = Theme.Radius.card, fill: Color = Theme.card) -> some View {
        self
            .padding(padding)
            .background(fill, in: .rect(cornerRadius: radius))
            .shadow(color: Theme.shadow, radius: 10, y: 4)
    }

    /// The paper background behind a whole screen.
    func paperBackground() -> some View {
        background(Theme.paper.ignoresSafeArea())
    }
}
