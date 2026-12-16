import SwiftUI

/// The scaffold every quiz step uses: the section header on top, scrolling content, and the bottom bar
/// pinned above the home indicator so large text scrolls instead of clipping.
struct QuizPage<Content: View, Bar: View>: View {
    var section: QuizSection?
    var progress: Double = 0
    var showsBar = true
    var background: Color = Theme.paper
    var alignment: HorizontalAlignment = .leading
    /// Form steps anchor to the bottom so the field being typed in stays above the bar and keyboard.
    var anchorsToBottom = false
    @ViewBuilder var content: Content
    @ViewBuilder var bar: Bar

    var body: some View {
        ScrollView {
            VStack(alignment: alignment, spacing: Theme.Spacing.lg) {
                content
            }
            .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .top))
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(anchorsToBottom ? .bottom : .top)
        .safeAreaInset(edge: .top, spacing: 0) {
            if let section {
                QuizProgressHeader(section: section, progress: progress, showsBar: showsBar)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, Theme.Spacing.xs)
                    .background(background)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            bar.background {
                LinearGradient(stops: [.init(color: background.opacity(0), location: 0),
                                       .init(color: background, location: 0.4)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            }
        }
        .background(background.ignoresSafeArea())
    }
}
