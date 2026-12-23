import SwiftUI

extension View {
    /// The white card on the oat background, or the raised surface in dark mode.
    func card(padding: CGFloat = Theme.Spacing.md) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
