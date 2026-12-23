import SwiftUI

/// A white card with a soft border, for cards that sit on the Journal's white sheet.
struct OutlinedCard: ViewModifier {
    var radius: CGFloat = Theme.Radius.card

    func body(content: Content) -> some View {
        content
            .background(Theme.surface, in: .rect(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(Theme.hairline, lineWidth: 1.5))
    }
}

extension View {
    func outlinedCard(radius: CGFloat = Theme.Radius.card) -> some View {
        modifier(OutlinedCard(radius: radius))
    }
}
