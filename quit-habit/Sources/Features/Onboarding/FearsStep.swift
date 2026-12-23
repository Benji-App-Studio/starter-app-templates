import SwiftUI

/// "What are your main fears and concerns?" — any number of chips, at least one.
struct FearsStep: View {
    let flow: OnboardingFlow
    let onContinue: () -> Void

    var body: some View {
        QuizPage(question: "What are your main fears and concerns?", canContinue: !flow.draft.fears.isEmpty, onContinue: onContinue) {
            WrapLayout(spacing: Theme.Spacing.sm) {
                ForEach(Fear.allCases) { fear in
                    ChoiceChip(title: fear.title, isSelected: flow.draft.fears.contains(fear)) {
                        flow.toggle(fear)
                    }
                }
            }
            .accessibilityHint("Choose as many as you like")
        }
        .sensoryFeedback(.selection, trigger: flow.draft.fears)
    }
}
