import SwiftUI

/// The app's card: white (or night) surface, 22 pt corners, a hairline edge and the soft shadow. The
/// shadow belongs to the surface, never to the words on it, and a tint always lies on the surface.
struct Card: ViewModifier {
    var padding = Theme.Spacing.card
    var tint = Color.clear
    /// Takes the full height it is offered, so cards side by side end on one line.
    var fillsHeight = false

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.card)
        content
            .padding(padding)
            .frame(maxWidth: .infinity, maxHeight: fillsHeight ? .infinity : nil, alignment: fillsHeight ? .top : .leading)
            .background(tint, in: shape)
            .background(Theme.surface.raised, in: shape)
            .overlay { shape.strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline) }
    }
}

extension View {
    func card(padding: CGFloat = Theme.Spacing.card, tint: Color = .clear, fillsHeight: Bool = false) -> some View {
        modifier(Card(padding: padding, tint: tint, fillsHeight: fillsHeight))
    }
}
