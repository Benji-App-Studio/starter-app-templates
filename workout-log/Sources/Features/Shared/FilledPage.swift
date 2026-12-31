import SwiftUI

/// A page with something fixed at the top and its content in the middle of the space that is left. When
/// the content is taller than that, the page scrolls.
struct FilledPage<Top: View, Content: View>: View {
    var spacing = Theme.Spacing.lg
    /// False keeps the content right under the top, for a page with a keyboard.
    var centers = true
    @ViewBuilder let top: Top
    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    top
                    Spacer(minLength: spacing)
                    content
                    if centers { Spacer(minLength: spacing) }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(maxWidth: .infinity, minHeight: centers ? proxy.size.height : nil, alignment: .top)
            }
            .environment(\.pageHeight, proxy.size.height)
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

extension FilledPage where Top == EmptyView {
    /// Everything in the middle.
    init(@ViewBuilder content: () -> Content) {
        self.init(top: { EmptyView() }, content: content)
    }
}
