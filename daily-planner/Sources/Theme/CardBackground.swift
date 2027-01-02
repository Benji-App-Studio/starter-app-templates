import SwiftUI

extension View {
    /// A rounded card on the page. Every group of rows sits in one.
    func card(padding: CGFloat = Theme.Spacing.md, radius: CGFloat = Theme.Radius.card) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: .rect(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(Theme.hairline))
    }
}
