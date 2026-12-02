import SwiftUI

/// The prompt for the current page: the welcome dial, a question, or the plan.
struct OnboardingPromptView: View {
    let step: OnboardingStep
    @Binding var dialProgress: Double
    @Binding var welcomeMood: Mood?
    @Binding var planReady: Bool

    var body: some View {
        switch step.kind {
        case .welcome:
            WelcomePrompt(step: step, progress: $dialProgress, mood: welcomeMood) { welcomeMood = $0 }
        case .question(let question):
            QuestionPrompt(step: step, question: question)
        case .plan:
            PlanPrompt(isReady: $planReady)
        }
    }
}
