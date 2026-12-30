import SwiftUI

/// The questionnaire layout: Nimbus and the question at the top, the answer control, and a compact
/// Continue pill near the bottom (above the keyboard while typing). A wheel, when a page has one, is
/// docked under the pill where the keyboard would be.
struct QuizPage<Content: View, Dock: View>: View {
    let question: String
    var canContinue = true
    let onContinue: () -> Void
    @ViewBuilder let content: Content
    @ViewBuilder let dock: Dock

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                MascotBubble(text: question)
                content
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        // A docked wheel is not a keyboard, so nothing scrolls the answer into view for it: when the
        // question runs long (large text), a page with a dock opens at the bottom, on its answer.
        // Short pages still sit at the top.
        .defaultScrollAnchor(.top, for: .alignment)
        .defaultScrollAnchor(Dock.self == EmptyView.self ? .top : .bottom, for: .initialOffset)
        // One inset for the pill and the dock together: two stacked bottom insets count the keyboard
        // twice and squeeze the page. A bar, so long answer lists soften under the pill and the dock.
        .safeAreaBar(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                PrimaryButton(title: "Continue", isEnabled: canContinue, isCompact: true, action: onContinue)
                    .padding(.top, Theme.Spacing.md)
                    .padding(.bottom, Theme.Spacing.sm)
                    .gustStill()
                dock
                    .gustDock()
            }
            .frame(maxWidth: .infinity)
            // Pinned controls stop growing at the largest standard size, like the paywall footer, so
            // at accessibility sizes the question and answer keep most of the screen.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
    }
}

extension QuizPage where Dock == EmptyView {
    init(question: String, canContinue: Bool = true, onContinue: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.question = question
        self.canContinue = canContinue
        self.onContinue = onContinue
        self.content = content()
        self.dock = EmptyView()
    }
}
