import SwiftUI

/// Side by side, or one under the other at accessibility text sizes, so words are never broken.
struct AdaptiveStack<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// How the parts line up when they stand one under the other.
    var alignment = HorizontalAlignment.center
    /// How they line up side by side.
    var rowAlignment = VerticalAlignment.center
    var spacing = Theme.Spacing.sm
    @ViewBuilder let content: Content

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: alignment, spacing: spacing))
            : AnyLayout(HStackLayout(alignment: rowAlignment, spacing: spacing))
        layout { content }
    }
}
