import Foundation

/// The onboarding flow: welcome, two questions, then the plan built from the answers.
/// The question ids (`goal`, `activity`) and option ids are read by `State/TargetMath.swift` to
/// compute the daily calorie target; change both files together.
enum OnboardingConfig {
    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            title: "Know where you stand, every meal",
            body: "Log what you eat in a few taps. The ring shows how much room is left today.",
            kind: .welcome
        ),
        OnboardingStep(
            id: "goal",
            title: "What do you want from the next few months?",
            body: "This sets the direction of your daily target.",
            kind: .question(OnboardingQuestion(id: "goal", options: [
                OnboardingOption(id: "lose", label: "Lose weight", detail: "A steady deficit of about 500 kcal a day"),
                OnboardingOption(id: "maintain", label: "Stay where I am", detail: "Eat around what you burn"),
                OnboardingOption(id: "gain", label: "Gain weight", detail: "A surplus of about 300 kcal a day"),
            ]))
        ),
        OnboardingStep(
            id: "activity",
            title: "How does a normal day look?",
            body: "Movement counts, even before any workout.",
            kind: .question(OnboardingQuestion(id: "activity", options: [
                OnboardingOption(id: "sitting", label: "Mostly sitting", detail: "Desk work, little walking"),
                OnboardingOption(id: "light", label: "On my feet some of the day", detail: "Errands, short walks, light chores"),
                OnboardingOption(id: "active", label: "Active most days", detail: "Regular workouts or a job on your feet"),
                OnboardingOption(id: "very", label: "Training hard", detail: "Physical work or daily intense training"),
            ]))
        ),
        OnboardingStep(
            id: "plan",
            title: "Your daily target",
            body: "A starting point from your goal and your days. Change it any time in Settings.",
            kind: .plan
        ),
    ]
}
