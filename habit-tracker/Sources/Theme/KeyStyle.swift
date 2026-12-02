import SwiftUI

/// The board's key surface: continuous 22 pt corners, a hairline edge and a short, tight shadow.
/// A pressed key sits one point lower and loses its shadow, like a key going into the board.
struct KeyStyle: ViewModifier {
    var fill: Color = Theme.surface
    var isPressed = false

    func body(content: Content) -> some View {
        content
            .background(fill, in: .rect(cornerRadius: Theme.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
            }
            .shadow(
                color: isPressed ? .clear : Theme.keyShadow,
                radius: Theme.Shadow.radius,
                y: isPressed ? 0 : Theme.Shadow.y
            )
            .offset(y: isPressed ? Theme.Shadow.y / 2 : 0)
    }
}

extension View {
    func key(fill: Color = Theme.surface, isPressed: Bool = false) -> some View {
        modifier(KeyStyle(fill: fill, isPressed: isPressed))
    }
}
