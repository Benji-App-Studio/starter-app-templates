import SwiftUI

/// Fills the space it is given, so Spacers inside it center the content, and scrolls once the content
/// grows taller than that, as it does at the largest text sizes. It spans the full width and adds the
/// gutter inside, so art and glows are not clipped at the edges; give the step's footer its own gutter.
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
                .padding(.horizontal, Theme.Spacing.gutter)
                .frame(width: proxy.size.width, alignment: Alignment(horizontal: alignment, vertical: .center))
                .frame(minHeight: proxy.size.height, alignment: Alignment(horizontal: alignment, vertical: .center))
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
    }
}
