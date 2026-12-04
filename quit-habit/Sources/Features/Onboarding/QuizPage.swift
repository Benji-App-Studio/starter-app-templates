import SwiftUI

/// The questionnaire layout: Nimbus and the question at the top, the answer control, and Continue
/// pinned at the bottom so long pages and large text scroll under it.
struct QuizPage<Content: View>: View {
    let question: String
    var canContinue = true
    let onContinue: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                MascotBubble(text: question)
                content
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .footerButton("Continue", isEnabled: canContinue, action: onContinue)
    }
}
