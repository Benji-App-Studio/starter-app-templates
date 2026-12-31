import SwiftUI

extension EnvironmentValues {
    /// Connects a tapped picture with the page that grows out of it. Each navigation stack has its own.
    @Entry var zoomSpace: Namespace.ID?
    /// The present minute. It moves on while the app is open, so "today" is right after midnight too.
    @Entry var now = Date.now
}

extension View {
    /// Marks the picture that a page grows out of.
    func zoomSource(_ id: String) -> some View {
        modifier(ZoomSource(id: id))
    }

    /// Lets this page grow out of the picture with the same id.
    func zoomsFrom(_ id: String) -> some View {
        modifier(ZoomsFrom(id: id))
    }
}

private struct ZoomSource: ViewModifier {
    let id: String
    @Environment(\.zoomSpace) private var space

    func body(content: Content) -> some View {
        if let space {
            content.matchedTransitionSource(id: id, in: space)
        } else {
            content
        }
    }
}

private struct ZoomsFrom: ViewModifier {
    let id: String
    @Environment(\.zoomSpace) private var space
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if let space, !id.isEmpty, !reduceMotion {
            content.navigationTransition(.zoom(sourceID: id, in: space))
        } else {
            content
        }
    }
}
