import Foundation

/// The onboarding flow: welcome, two questions, then the journal built from the answers.
/// Keep the question ids (`focus`, `checkInTime`) and their option ids: `JournalConfig` reads them
/// for the daily prompt and the reminder hour.
enum OnboardingConfig {
    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            title: "One honest minute a day",
            body: "Slide to how you feel, name what shaped it, write a line. Over the weeks a picture of your year fills in.",
            kind: .welcome
        ),
        OnboardingStep(
            id: "focus",
            title: "What brings you here?",
            body: "It sets the prompt you see every day.",
            kind: .question(OnboardingQuestion(id: "focus", options: [
                OnboardingOption(id: "patterns", label: "Understand what moves my mood"),
                OnboardingOption(id: "gratitude", label: "Notice the good more often"),
                OnboardingOption(id: "stress", label: "Get worries out of my head"),
                OnboardingOption(id: "habit", label: "Keep a simple daily record"),
            ]))
        ),
        OnboardingStep(
            id: "checkInTime",
            title: "When is a good moment to check in?",
            body: "It sets the hour of your reminder. Turn the reminder on in Settings whenever you want it.",
            kind: .question(OnboardingQuestion(id: "checkInTime", options: [
                OnboardingOption(id: "morning", label: "Morning, with coffee"),
                OnboardingOption(id: "midday", label: "Around lunch"),
                OnboardingOption(id: "evening", label: "In the evening"),
                OnboardingOption(id: "night", label: "Right before bed"),
            ]))
        ),
        OnboardingStep(
            id: "plan",
            title: "Your journal is ready",
            body: "Built from your answers.",
            kind: .plan
        ),
    ]
}
