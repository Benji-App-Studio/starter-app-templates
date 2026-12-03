import SwiftUI

extension View {
    /// Fades the sky in under the status bar so content scrolled up never sits behind the clock
    /// or the Dynamic Island.
    func skyHeaderFade() -> some View {
        overlay(alignment: .top) {
            GeometryReader { proxy in
                LinearGradient(colors: [Theme.skyTop, Theme.skyTop.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: proxy.safeAreaInsets.top + Theme.Spacing.xl)
                    .ignoresSafeArea(edges: .top)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}
