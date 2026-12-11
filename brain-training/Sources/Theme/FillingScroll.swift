import SwiftUI

/// A scroll view whose content is at least as tall as the screen, so spacers centre it at normal
/// text sizes and it scrolls instead of clipping at the largest ones.
struct FillingScroll<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
    }
}
