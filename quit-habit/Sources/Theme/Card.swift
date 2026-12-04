import SwiftUI

/// The app's card: white (or night) surface, 22 pt corners, a hairline edge and the soft shadow.
struct Card: ViewModifier {
    var padding = Theme.Spacing.card
    var fill = Theme.surface

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
            }
            .shadow(color: Theme.shadowContact, radius: Theme.Shadow.contactRadius, y: Theme.Shadow.contactY)
            .shadow(color: Theme.shadowAmbient, radius: Theme.Shadow.ambientRadius, y: Theme.Shadow.ambientY)
    }
}

extension View {
    func card(padding: CGFloat = Theme.Spacing.card, fill: Color = Theme.surface) -> some View {
        modifier(Card(padding: padding, fill: fill))
    }
}
