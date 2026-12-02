import Foundation

/// The onboarding flow: welcome, two questions and the plan built from the answers. The four steps
/// are the four set numbers in the header. `experience` picks the split (see `StarterPlans`) and
/// `daysPerWeek` the goal on the week ring.
enum OnboardingConfig {
    static let experienceID = "experience"
    static let daysID = "daysPerWeek"

    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            kind: .welcome,
            title: "Every set, written down",
            body: "Start a routine, log weight and reps while you rest, and watch the numbers beat last week."
        ),
        OnboardingStep(
            id: experienceID,
            kind: .question,
            title: "How long have you been lifting?",
            body: "Picks the split your first routines follow. You can rebuild them any time.",
            question: OnboardingQuestion(id: experienceID, options: [
                OnboardingOption(id: "new", label: "Just starting", detail: "Full body, twice a week"),
                OnboardingOption(id: "some", label: "Under a year", detail: "Full body A and B"),
                OnboardingOption(id: "solid", label: "One to three years", detail: "Push, pull, legs"),
                OnboardingOption(id: "advanced", label: "Three years or more", detail: "Upper and lower, four days"),
            ])
        ),
        OnboardingStep(
            id: daysID,
            kind: .question,
            title: "How many days a week?",
            body: "Sets the goal on your week ring. Missed days do not reset anything.",
            question: OnboardingQuestion(id: daysID, options: [
                OnboardingOption(id: "2", label: "2"),
                OnboardingOption(id: "3", label: "3"),
                OnboardingOption(id: "4", label: "4"),
                OnboardingOption(id: "5", label: "5"),
            ])
        ),
        OnboardingStep(
            id: "plan",
            kind: .plan,
            title: "Your plan",
            body: "Built from your answers. Everything here can be changed later."
        ),
    ]
}
