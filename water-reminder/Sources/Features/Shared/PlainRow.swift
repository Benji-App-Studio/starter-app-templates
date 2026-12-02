import SwiftUI

/// List rows that sit straight on the page: no row background, the screen gutter on both sides.
struct PlainRow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 0, leading: Theme.Spacing.gutter, bottom: 0, trailing: Theme.Spacing.gutter))
    }
}

extension View {
    func plainRow() -> some View {
        modifier(PlainRow())
    }
}
