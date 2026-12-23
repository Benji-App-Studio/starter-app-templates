import SwiftUI

/// The midnight panel every game draws on, the same in light and dark appearance.
struct BoardPanel: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.board, in: .rect(cornerRadius: Theme.Radius.tile))
            .dynamicTypeSize(...Theme.boardTypeLimit)
    }
}

extension View {
    func boardPanel() -> some View {
        modifier(BoardPanel())
    }
}
