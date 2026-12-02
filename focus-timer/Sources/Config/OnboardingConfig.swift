import Foundation

/// The onboarding flow: welcome, three questions, and the plan built from the answers.
/// The dial above the questions reacts to `sessionLength` and `dailyGoal`; `purpose` picks the
/// first label suggestions (see `LabelSuggestions`). Keep the question ids and the numeric option
/// ids of `sessionLength` and `dailyGoal`, because the timer reads them.
enum OnboardingConfig {
    enum QuestionID {
        static let purpose = "purpose"
        static let sessionLength = "sessionLength"
        static let dailyGoal = "dailyGoal"
    }

    /// Shown on the plan step while the dial winds up, above the real numbers being set.
    static let buildingTitle = "Setting your dial"

    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            title: "Set the dial, then put the phone down",
            body: "\(AppConfig.name) is a kitchen timer for your attention. Every session you finish is saved, so the focused hours add up where you can see them."
        ),
        OnboardingStep(
            id: "purpose",
            title: "What are you focusing on?",
            body: "This picks the first labels for your sessions. You can type your own any time.",
            question: OnboardingQuestion(id: QuestionID.purpose, options: [
                OnboardingOption(id: "study", label: "Studying", detail: "Reading, revision, problem sets", symbol: "book.closed"),
                OnboardingOption(id: "work", label: "Work", detail: "Deep work, writing, planning", symbol: "briefcase"),
                OnboardingOption(id: "creative", label: "Creative projects", detail: "Drawing, music, writing", symbol: "paintpalette"),
                OnboardingOption(id: "mixed", label: "A bit of everything", symbol: "square.grid.2x2"),
            ])
        ),
        OnboardingStep(
            id: "length",
            title: "How long can you hold focus?",
            body: "Your dial starts here. Turn it to any length before a session.",
            question: OnboardingQuestion(id: QuestionID.sessionLength, options: [
                OnboardingOption(id: "15", label: "15 minutes", detail: "Short bursts"),
                OnboardingOption(id: "25", label: "25 minutes", detail: "The classic, with a 5-minute break"),
                OnboardingOption(id: "45", label: "45 minutes", detail: "Settled in, with a 10-minute break"),
                OnboardingOption(id: "50", label: "50 minutes", detail: "Deep work"),
            ])
        ),
        OnboardingStep(
            id: "goal",
            title: "How many sessions a day?",
            body: "A full day keeps your streak going. Pick something you can hit on a busy day too.",
            question: OnboardingQuestion(id: QuestionID.dailyGoal, options: [
                OnboardingOption(id: "2", label: "2 sessions", detail: "A steady start"),
                OnboardingOption(id: "4", label: "4 sessions", detail: "A solid morning"),
                OnboardingOption(id: "6", label: "6 sessions", detail: "Most of a workday"),
                OnboardingOption(id: "8", label: "8 sessions", detail: "A full day of deep work"),
            ])
        ),
        OnboardingStep(
            id: "plan",
            title: "Your plan",
            body: "Change any of this later in Settings.",
            isPlan: true
        ),
    ]
}
