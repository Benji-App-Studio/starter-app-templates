import SwiftUI

/// The pinned strip over a scrolling page that holds its close button. Solid behind the status bar
/// and the button, fading out below, so body text never runs under either.
struct TopBar<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        HStack(spacing: 0) {
            content()
        }
        .frame(height: Theme.Size.tapTarget)
        .padding(.horizontal, Theme.Spacing.xs)
        .background {
            Theme.background
                .overlay(alignment: .bottom) {
                    LinearGradient(colors: [Theme.background, Theme.background.opacity(0)],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: Theme.Size.fade)
                        .offset(y: Theme.Size.fade)
                        .allowsHitTesting(false)
                }
                .ignoresSafeArea(edges: .top)
        }
    }
}
