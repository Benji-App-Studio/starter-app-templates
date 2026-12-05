import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    var symbol: String?
}

struct OnboardingQuestion: Hashable {
    /// Key the answer is stored under in `AppModel.answers`.
    let id: String
    let options: [OnboardingOption]
}

struct OnboardingStep: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    /// SF Symbol shown in the visual slot.
    let symbol: String
    /// Single-choice question. The button stays disabled until an option is picked.
    var question: OnboardingQuestion?
}

/// The onboarding flow: welcome, two questions, closing. A niche edits this list; the
/// last step's button says "Get started" and finishes onboarding.
enum OnboardingConfig {
    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            title: "Welcome to \(AppConfig.name)",
            body: "Two quick questions so the app fits the way you want to use it.",
            symbol: "hand.wave"
        ),
        OnboardingStep(
            id: "goal",
            title: "What brings you here?",
            body: "Pick the one that matters most right now.",
            symbol: "flag",
            question: OnboardingQuestion(id: "goal", options: [
                OnboardingOption(id: "start", label: "Start something new", symbol: "sparkle"),
                OnboardingOption(id: "track", label: "Keep track of my progress", symbol: "chart.line.uptrend.xyaxis"),
                OnboardingOption(id: "learn", label: "Learn as I go", symbol: "book"),
                OnboardingOption(id: "curious", label: "Just looking around", symbol: "eye"),
            ])
        ),
        OnboardingStep(
            id: "frequency",
            title: "How often will you use it?",
            body: "This sets a realistic starting pace. You can change it later.",
            symbol: "calendar",
            question: OnboardingQuestion(id: "frequency", options: [
                OnboardingOption(id: "daily", label: "Every day", symbol: "sun.max"),
                OnboardingOption(id: "few", label: "A few times a week", symbol: "calendar.badge.clock"),
                OnboardingOption(id: "weekly", label: "Once a week", symbol: "calendar"),
            ])
        ),
        OnboardingStep(
            id: "ready",
            title: "You are set",
            body: "Your answers are saved. Next, pick a plan and start.",
            symbol: "checkmark.circle"
        ),
    ]
}
