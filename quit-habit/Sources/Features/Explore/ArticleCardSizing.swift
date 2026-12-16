import SwiftUI

/// A fixed tile like the reference; at accessibility sizes the card takes most of the screen
/// width and grows with its title instead of cutting it.
struct ArticleCardSizing: ViewModifier {
    let isAccessibilitySize: Bool

    func body(content: Content) -> some View {
        if isAccessibilitySize {
            content
                .frame(maxHeight: .infinity, alignment: .top)
                .containerRelativeFrame(.horizontal, count: 6, span: 5, spacing: Theme.Spacing.sm)
        } else {
            content
                .frame(width: Theme.Size.exploreCard, height: Theme.Size.exploreCard * 1.45)
        }
    }
}
