import SwiftUI

/// The body of one onboarding step.
struct StepContent: View {
    let step: OnboardingStep
    @Binding var picks: [String: Set<String>]

    var body: some View {
        switch step {
        case .welcome:
            WelcomeStep()
        case .question(let question):
            QuestionStep(question: question, selection: picks[question.id] ?? []) { title in
                toggle(title, in: question)
            }
        case .budgetTour:
            BudgetTourStep()
        case .goalsTour:
            GoalsTourStep()
        case .reviews:
            ReviewsStep()
        }
    }

    private func toggle(_ title: String, in question: OnboardingQuestion) {
        var chosen = picks[question.id] ?? []
        if question.allowsMultiple {
            if chosen.contains(title) { chosen.remove(title) } else { chosen.insert(title) }
        } else {
            chosen = [title]
        }
        picks[question.id] = chosen
    }
}
