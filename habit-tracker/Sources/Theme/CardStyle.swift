import SwiftUI

extension View {
    /// A white (plum in dark) rounded card with a faint warm shadow: Me cards, editor groups, stats.
    func card(padding: CGFloat = Theme.Spacing.md) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .shadow(color: Theme.shadow, radius: 8, y: 2)
    }
}
