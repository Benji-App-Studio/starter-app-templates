import SwiftUI

/// The scrolling body of a log step: the question, a hint, then the step's own content.
struct StepPage<Content: View>: View {
    let question: String
    var hint: String?
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                StepHeader(title: question, subtitle: hint)
                content
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
    }
}
