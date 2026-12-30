import SwiftUI

/// Opens a page out of the card with the same id. Without one, the page arrives as usual.
struct ZoomTargetModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let id: String?
    let space: Namespace.ID

    func body(content: Content) -> some View {
        if let id, !reduceMotion {
            content.navigationTransition(.zoom(sourceID: id, in: space))
        } else {
            content
        }
    }
}

extension View {
    /// Opens this page out of the card marked with `zoomSource(id)`.
    func zooms(from id: String?, in space: Namespace.ID) -> some View { modifier(ZoomTargetModifier(id: id, space: space)) }
}
