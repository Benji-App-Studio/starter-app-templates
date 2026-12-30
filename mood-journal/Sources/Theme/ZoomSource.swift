import SwiftUI

extension EnvironmentValues {
    /// The space in which a tapped card and the page it opens find each other.
    @Entry var zoomSpace: Namespace.ID?
}

/// Marks a card that grows into the page it opens.
struct ZoomSourceModifier: ViewModifier {
    @Environment(\.zoomSpace) private var space
    let id: String

    func body(content: Content) -> some View {
        if let space {
            content.matchedTransitionSource(id: id, in: space)
        } else {
            content
        }
    }
}

extension View {
    /// Marks this card as the place a page opens out of.
    func zoomSource(_ id: String) -> some View { modifier(ZoomSourceModifier(id: id)) }
}
