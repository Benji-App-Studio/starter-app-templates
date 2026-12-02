import SwiftUI

/// What sits in the question slot for a step: the welcome page, a question, or the plan.
struct StepContent: View {
    let step: OnboardingStep
    let currency: String
    let onPlanReady: () -> Void

    var body: some View {
        if step.isPlan {
            PlanBlock(step: step, onReady: onPlanReady)
        } else if let question = step.question {
            QuestionBlock(step: step, question: question)
        } else {
            WelcomeBlock(step: step, currency: currency)
        }
    }
}
