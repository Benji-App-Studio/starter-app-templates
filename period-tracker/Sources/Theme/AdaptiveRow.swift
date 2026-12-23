import SwiftUI

/// Lays its children side by side, or stacks them at the accessibility text sizes so that words
/// keep whole lines instead of breaking letter by letter.
struct AdaptiveRow<Content: View>: View {
    var spacing: CGFloat = Theme.Spacing.sm
    @ViewBuilder let content: Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: spacing))
            : AnyLayout(HStackLayout(spacing: spacing))
        layout { content }
    }
}
