import SwiftUI

/// A horizontally scrolling row of chips that runs edge to edge but starts on the gutter.
struct ChipRow<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                content
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xxs)
        }
        .scrollIndicators(.hidden)
        .padding(.horizontal, -Theme.Spacing.gutter)
    }
}
