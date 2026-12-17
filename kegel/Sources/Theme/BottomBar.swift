import SwiftUI

/// The pinned strip under a scrolling page that holds its main action. The page's own colour fades
/// in above it, so content slides under softly instead of being cut by a hard edge.
struct BottomBar<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            content()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xs)
        .background {
            Theme.background
                .overlay(alignment: .top) {
                    LinearGradient(colors: [Theme.background.opacity(0), Theme.background],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: Theme.Size.fade)
                        .offset(y: -Theme.Size.fade)
                        .allowsHitTesting(false)
                }
                .ignoresSafeArea(edges: .bottom)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
