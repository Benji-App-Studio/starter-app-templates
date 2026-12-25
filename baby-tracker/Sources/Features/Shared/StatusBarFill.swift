import SwiftUI

/// Fills the status bar area with the page colour on a screen that hides the navigation bar, so
/// rows that scroll up do not show behind the clock.
struct StatusBarFill: ViewModifier {
    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .top, spacing: 0) {
            Theme.background
                .frame(height: 1)
                .frame(maxWidth: .infinity)
                .background(Theme.background, ignoresSafeAreaEdges: .top)
        }
    }
}

extension View {
    func statusBarFill() -> some View { modifier(StatusBarFill()) }
}
