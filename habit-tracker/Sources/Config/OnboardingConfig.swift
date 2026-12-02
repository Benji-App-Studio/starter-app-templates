import Foundation

/// The onboarding flow: welcome, two questions, and the plan built from the answers. The four
/// steps are the four dots in the header. `focus` picks the starter habits and `checkin` the
/// reminder time (see `HabitStarters`).
enum OnboardingConfig {
    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            kind: .welcome,
            title: "One dot a day",
            body: "Pick a few habits, hold a tile to check one off, and watch the grid fill in. Two quick questions first."
        ),
        OnboardingStep(
            id: "focus",
            kind: .question,
            title: "What do you want to work on first?",
            body: "You get four starter habits for it. Change them any time.",
            question: OnboardingQuestion(id: "focus", options: [
                OnboardingOption(id: "health", label: "Health and energy", symbol: "heart.fill"),
                OnboardingOption(id: "focus", label: "Focus and deep work", symbol: "laptopcomputer"),
                OnboardingOption(id: "mind", label: "Calm and headspace", symbol: "leaf.fill"),
                OnboardingOption(id: "learn", label: "Learning a skill", symbol: "book.fill"),
            ])
        ),
        OnboardingStep(
            id: "checkin",
            kind: .question,
            title: "When will you check in?",
            body: "This sets the reminder time for your habits. Each habit can have its own later.",
            question: OnboardingQuestion(
                id: "checkin",
                options: HabitStarters.checkinTimes.map { time in
                    OnboardingOption(id: time.id, label: time.label, symbol: time.symbol, detail: time.formatted)
                }
            )
        ),
        OnboardingStep(
            id: "plan",
            kind: .plan,
            title: "Your plan",
            body: "Four starter habits and a daily reminder. Tap any you do not want."
        ),
    ]
}
