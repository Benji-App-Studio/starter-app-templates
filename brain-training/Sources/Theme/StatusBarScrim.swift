import SwiftUI

/// Paints the page colour (or the screen's own fill, such as the hero's) behind the status bar on
/// full-screen scroll views (tabs that hide the navigation bar, onboarding, the paywall flow), so
/// scrolled content never runs under the clock. A zero-height top inset whose background reaches
/// up into the status bar works however the scroll view is laid out.
struct StatusBarScrim: ViewModifier {
    var fill: Color = Theme.background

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
    func statusBarScrim(_ fill: Color = Theme.background) -> some View {
        modifier(StatusBarScrim(fill: fill))
    }
}
