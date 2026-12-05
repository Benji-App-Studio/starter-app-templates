import SwiftUI

/// Paints the page colour (or the screen's own fill) behind the status bar on full-screen scroll
/// views, so scrolled content never runs under the clock.
struct StatusBarScrim: ViewModifier {
    var fill: ThemeColor = Theme.background

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .top, spacing: 0) {
            Color.clear
                .frame(height: 0)
                .background(fill.ignoresSafeArea(edges: .top))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

extension View {
    func statusBarScrim(_ fill: ThemeColor = Theme.background) -> some View {
        modifier(StatusBarScrim(fill: fill))
    }
}
