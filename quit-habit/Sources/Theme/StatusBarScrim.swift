import SwiftUI

/// Fills the status bar area with the page colour on screens without a navigation bar, so content
/// scrolling up passes under it instead of colliding with the clock.
struct StatusBarScrim: ViewModifier {
    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .top, spacing: 0) {
            // A zero-height bar: its background reaches up through the status bar safe area.
            Color.clear
                .frame(height: 0)
                .background(Theme.background)
        }
    }
}

extension View {
    func statusBarScrim() -> some View {
        modifier(StatusBarScrim())
    }
}
