import SwiftUI

/// A row that becomes a column at accessibility text sizes, so side-by-side figures wrap instead of
/// clipping. Same children, same order; only the axis changes.
struct AdaptiveStack<Content: View>: View {
    var rowAlignment: VerticalAlignment = .top
    var spacing: CGFloat = Theme.Spacing.sm
    /// Space between items once they stack.
    var stackedSpacing: CGFloat = Theme.Spacing.sm
    @ViewBuilder let content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: stackedSpacing))
            : AnyLayout(HStackLayout(alignment: rowAlignment, spacing: spacing))
        layout { content }
    }
}
