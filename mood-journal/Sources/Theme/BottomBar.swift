import SwiftUI

/// A pinned bottom area on paper. The page fades into it, so scrolled rows never show through or
/// beside the button.
struct BottomBar<Content: View>: View {
    var inset: CGFloat = Theme.Spacing.gutter
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [Theme.paper.opacity(0), Theme.paper], startPoint: .top, endPoint: .bottom)
                .frame(height: Theme.Spacing.lg)
                .allowsHitTesting(false)
            content
                .padding(.horizontal, inset)
                .padding(.bottom, Theme.Spacing.xs)
                .frame(maxWidth: .infinity)
                .background(Theme.paper.ignoresSafeArea(edges: .bottom))
        }
    }
}
