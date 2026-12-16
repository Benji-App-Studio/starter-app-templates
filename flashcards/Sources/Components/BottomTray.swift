import SwiftUI

/// A white panel rising from the bottom edge with rounded top corners. Holds the answers on
/// question screens so the question keeps the open space above.
struct BottomTray<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            content
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xs)
        .frame(maxWidth: .infinity)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.tray, topTrailingRadius: Theme.Radius.tray)
                .fill(Theme.surface)
                .ignoresSafeArea(edges: .bottom)
        }
    }
}
