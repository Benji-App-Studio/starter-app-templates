import SwiftUI

/// Tiles of one height side by side; one under the other when the text is very large.
struct TileRow<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        if textSize.isAccessibilitySize {
            VStack(spacing: Theme.Spacing.sm) { content }
        } else {
            HStack(spacing: Theme.Spacing.sm) { content }.fixedSize(horizontal: false, vertical: true)
        }
    }
}
