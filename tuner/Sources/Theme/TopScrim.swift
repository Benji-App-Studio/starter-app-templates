import SwiftUI

/// For a scroll view whose photo runs under the status bar: once the content scrolls, a dark fade
/// covers the top so text never runs through the clock or under the back and close buttons. At
/// rest it is invisible, so the photo still bleeds to the top edge.
struct TopScrim: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isScrolled = false

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top > Theme.Spacing.md
            } action: { _, scrolled in
                isScrolled = scrolled
            }
            .overlay(alignment: .top) {
                LinearGradient(stops: [
                    .init(color: Theme.background, location: 0),
                    .init(color: Theme.background, location: 0.6),
                    .init(color: Theme.background.opacity(0), location: 1),
                ], startPoint: .top, endPoint: .bottom)
                .frame(height: Theme.Size.topScrim)
                .ignoresSafeArea(.container, edges: .top)
                .opacity(isScrolled ? 1 : 0)
                .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: isScrolled)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
    }
}

extension View {
    /// See `TopScrim`. Put it on the scroll view, after `ignoresSafeArea`.
    func topScrim() -> some View {
        modifier(TopScrim())
    }
}
