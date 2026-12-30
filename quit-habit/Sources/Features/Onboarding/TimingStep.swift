import SwiftUI

/// "When do you want to quit smoking, {name}?"
struct TimingStep: View {
    let flow: OnboardingFlow
    let onContinue: () -> Void

    var body: some View {
        QuizPage(question: "When do you want to quit smoking, \(flow.draft.displayName)?", canContinue: flow.draft.timing != nil, onContinue: onContinue) {
            GustStack(spacing: Theme.Spacing.sm) {
                ForEach(QuitTiming.allCases) { timing in
                    AnswerRow(title: timing.title, isSelected: flow.draft.timing == timing) {
                        flow.choose(timing)
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: flow.draft.timing)
    }
}
