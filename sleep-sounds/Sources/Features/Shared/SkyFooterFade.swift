import SwiftUI

extension View {
    /// Puts solid sky behind a pinned bottom bar, with a short fade above it, so scrolled content
    /// goes under the bar cleanly instead of showing through the terms or a disabled button.
    func skyFooterFade() -> some View {
        background {
            VStack(spacing: 0) {
                LinearGradient(colors: [Theme.skyBottom.opacity(0), Theme.skyBottom], startPoint: .top, endPoint: .bottom)
                    .frame(height: Theme.Spacing.hero)
                Theme.skyBottom
            }
            .padding(.top, -Theme.Spacing.hero)
            .ignoresSafeArea(edges: .bottom)
        }
    }
}
