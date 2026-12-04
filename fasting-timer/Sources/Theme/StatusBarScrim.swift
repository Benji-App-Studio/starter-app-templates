import SwiftUI

/// Paints the page colour behind the status bar on full-screen scroll views (tabs that hide the
/// navigation bar, the paywall flow), so scrolled content never runs under the clock. A
/// zero-height top inset whose background reaches up into the status bar works however the
/// scroll view is laid out.
struct StatusBarScrim: ViewModifier {
    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .top, spacing: 0) {
            Color.clear
                .frame(height: 0)
                .background(Theme.background.ignoresSafeArea(edges: .top))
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
