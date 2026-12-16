import SwiftUI

/// Fills the space it is given, so Spacers inside it center the content, and scrolls once the content
/// grows taller than that, as it does at the largest text sizes.
struct CenteredScroll<Content: View>: View {
    var alignment: HorizontalAlignment = .center
    var spacing: CGFloat?
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: alignment, spacing: spacing) {
                    content
                }
                .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: Alignment(horizontal: alignment, vertical: .center))
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
    }
}
