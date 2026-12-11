import SwiftUI

/// The white card every block on the tabs sits on.
struct CardBackground: ViewModifier {
    var padding: CGFloat = Theme.Spacing.md
    var fill: ThemeColor = Theme.surface

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: .rect(cornerRadius: Theme.Radius.card))
    }
}

extension View {
    func card(padding: CGFloat = Theme.Spacing.md, fill: ThemeColor = Theme.surface) -> some View {
        modifier(CardBackground(padding: padding, fill: fill))
    }
}
