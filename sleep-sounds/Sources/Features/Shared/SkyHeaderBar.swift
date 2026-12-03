import SwiftUI

extension View {
    /// Puts solid sky behind a pinned top bar, up through the status bar, with a short fade below it,
    /// so text scrolled up goes under the bar instead of under its buttons.
    func skyHeaderBar() -> some View {
        background {
            VStack(spacing: 0) {
                Theme.skyTop
                LinearGradient(colors: [Theme.skyTop, Theme.skyTop.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: Theme.Spacing.xl)
            }
            .padding(.bottom, -Theme.Spacing.xl)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}
