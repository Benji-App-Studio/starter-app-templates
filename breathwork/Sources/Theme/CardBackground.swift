import SwiftUI

extension View {
    /// A rounded surface card on the tab pages.
    func card(padding: CGFloat = Theme.Spacing.md) -> some View {
        self
            .padding(padding)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
