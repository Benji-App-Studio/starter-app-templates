import SwiftUI

/// Picks the section for a step.
struct OnboardingStepContent: View {
    let step: OnboardingStep
    @Binding var planReady: Bool

    var body: some View {
        switch step.kind {
        case .welcome:
            WelcomeStep(step: step)
        case .question(let question):
            QuestionStep(step: step, question: question)
        case .plan:
            PlanStep(step: step, isReady: $planReady)
        }
    }
}
