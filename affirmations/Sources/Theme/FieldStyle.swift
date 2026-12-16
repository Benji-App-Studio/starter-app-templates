import SwiftUI

extension View {
    /// The look of a text field or form card on the paper: the answer-card glass, with the rim
    /// turning forest while the field has focus.
    func fieldCard(isFocused: Bool = false, cornerRadius: CGFloat = Theme.Radius.button) -> some View {
        background(Theme.cardFill, in: .rect(cornerRadius: cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(isFocused ? Theme.action.opacity(0.85) : Theme.cardStroke, lineWidth: isFocused ? 1.5 : 1)
            }
            .shadow(color: .black.opacity(0.025), radius: 4, y: 2)
            .animation(Motion.quick, value: isFocused)
    }
}
