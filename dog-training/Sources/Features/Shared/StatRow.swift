import SwiftUI

/// Stat tiles side by side, stacked when the text is at an accessibility size so values and labels
/// never break mid-word.
struct StatRow<Content: View>: View {
    @ViewBuilder let content: Content

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        layout { content }
    }
}
