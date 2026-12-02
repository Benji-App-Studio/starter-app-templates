import Foundation

/// The onboarding flow: welcome, two questions, then the plan built from both answers.
/// `experience` picks the starting plan and `lastMeal` the hour the fast starts; the timer reads
/// both ids, so keep them (and the option ids) when you rewrite the copy.
enum OnboardingConfig {
    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            title: "Fasting, kept simple",
            body: "Hold to start a fast, watch the hours fill the ring, end it when the marker turns gold. Two questions and your plan is set."
        ),
        OnboardingStep(
            id: "experience",
            title: "Have you fasted before?",
            body: "This picks your starting plan. You can change it any time from the timer.",
            question: OnboardingQuestion(id: "experience", options: [
                OnboardingOption(id: "new", label: "Never, this is my first time", detail: "Start with 14:10"),
                OnboardingOption(id: "some", label: "A few times", detail: "Start with 16:8"),
                OnboardingOption(id: "regular", label: "Most weeks", detail: "Start with 18:6"),
                OnboardingOption(id: "advanced", label: "I fast most days", detail: "Start with 20:4"),
            ])
        ),
        OnboardingStep(
            id: "lastMeal",
            title: "When do you usually finish your last meal?",
            body: "Your fast starts when eating stops. This sets your eating window and the daily reminder.",
            question: OnboardingQuestion(id: "lastMeal", options: [
                OnboardingOption(id: "18", label: "Around 6 PM"),
                OnboardingOption(id: "19", label: "Around 7 PM"),
                OnboardingOption(id: "20", label: "Around 8 PM"),
                OnboardingOption(id: "21", label: "9 PM or later"),
            ])
        ),
        OnboardingStep(
            id: "plan",
            title: "Your plan",
            body: "Built from your answers. Everything here can be changed in Settings."
        ),
    ]
}
