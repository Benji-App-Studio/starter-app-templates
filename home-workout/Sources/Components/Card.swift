import SwiftUI

extension View {
    /// The one card surface: white (navy at night), 20 pt corners, a hairline edge, no shadow.
    func card(padding: CGFloat = Theme.Spacing.md) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline)
            }
    }
}
