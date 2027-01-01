import SwiftUI

/// Side by side at normal text sizes, and one under the other at the large accessibility sizes.
struct TextFitStack<Content: View>: View {
    var alignment: VerticalAlignment = .center
    /// How the lines stand when they are one under the other.
    var lines: HorizontalAlignment = .leading
    var spacing = Theme.Spacing.xs
    @ViewBuilder let content: Content
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        let layout = textSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: lines, spacing: spacing))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout { content }
    }
}
