import SwiftUI

/// A row that becomes a column at accessibility text sizes, so side-by-side content wraps
/// downwards instead of clipping. Same children, same order; only the axis changes.
struct AdaptiveStack<Content: View>: View {
    var rowAlignment: VerticalAlignment = .center
    var rowSpacing = Theme.Spacing.sm
    var columnAlignment: HorizontalAlignment = .leading
    var columnSpacing = Theme.Spacing.xs
    @ViewBuilder let content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: columnAlignment, spacing: columnSpacing))
            : AnyLayout(HStackLayout(alignment: rowAlignment, spacing: rowSpacing))
        layout { content }
    }
}
