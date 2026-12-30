import SwiftUI

/// A tile that grows with the text; at accessibility sizes the card takes most of the screen
/// width and grows with its title instead of cutting it.
struct ArticleCardSizing: ViewModifier {
    let isAccessibilitySize: Bool
    @ScaledMetric(relativeTo: .callout) private var height = Theme.Size.exploreCard * 1.2

    func body(content: Content) -> some View {
        if isAccessibilitySize {
            content
                .frame(maxHeight: .infinity, alignment: .top)
                .containerRelativeFrame(.horizontal, count: 6, span: 5, spacing: Theme.Spacing.sm)
        } else {
            content
                .frame(width: Theme.Size.exploreCard, height: height, alignment: .top)
        }
    }
}
