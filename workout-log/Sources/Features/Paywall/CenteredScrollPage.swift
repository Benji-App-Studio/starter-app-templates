import SwiftUI

/// A page's content centred in the space between the header and the dock, scrolling only when large
/// text makes it taller than the screen.
struct CenteredScrollPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ViewThatFits(in: .vertical) {
            content
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xl)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            ScrollView {
                content
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.xl)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}
