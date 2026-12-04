import SwiftUI

/// Paints the page colour behind the status bar on tab screens that hide the navigation bar, so
/// scrolled content never runs under the clock.
struct StatusBarScrim: ViewModifier {
    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            Theme.background
                .frame(height: 0)
                .ignoresSafeArea(edges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

extension View {
    func statusBarScrim() -> some View {
        modifier(StatusBarScrim())
    }
}
