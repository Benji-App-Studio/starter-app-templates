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
        .footerButton("Continue", isEnabled: canContinue, fade: .clear, action: onContinue)
        .safeAreaInset(edge: .bottom, spacing: 0) { dock }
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
