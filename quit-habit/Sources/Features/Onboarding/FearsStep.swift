import SwiftUI

/// "What are your main fears and concerns?" — any number of chips, at least one.
struct FearsStep: View {
    let flow: OnboardingFlow
    let onContinue: () -> Void

    var body: some View {
        QuizPage(question: "What are your main fears and concerns?", canContinue: !flow.draft.fears.isEmpty, onContinue: onContinue) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Pick as many as you like.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                WrapLayout(spacing: Theme.Spacing.xs) {
                    ForEach(Fear.allCases) { fear in
                        ChoiceChip(title: fear.title, isSelected: flow.draft.fears.contains(fear)) {
                            flow.toggle(fear)
                        }
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: flow.draft.fears)
    }
}
