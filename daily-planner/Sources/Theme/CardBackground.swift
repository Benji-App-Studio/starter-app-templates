import SwiftUI

extension View {
    /// A white rounded card on the page, with a hairline instead of a shadow.
    func card(padding: CGFloat = Theme.Spacing.md, radius: CGFloat = Theme.Radius.card) -> some View {
        self
            .padding(padding)
            .background(Theme.surface, in: .rect(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(Theme.hairline))
    }
}
