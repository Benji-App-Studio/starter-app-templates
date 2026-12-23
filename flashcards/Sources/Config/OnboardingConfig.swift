import SwiftUI

/// Copy and choices for onboarding. Answers are stored in `AppModel.answers` under these ids.
enum OnboardingConfig {
    static let goals: [OnboardingOption] = [
        OnboardingOption(id: "languages", label: "Learn languages", symbol: "translate", tint: Theme.accent),
        OnboardingOption(id: "exam", label: "Prepare for an exam", symbol: "list.clipboard", tint: Theme.warning),
        OnboardingOption(id: "other", label: "Something else", symbol: "atom", tint: Theme.success),
    ]

    static let languages: [OnboardingOption] = [
        OnboardingOption(id: "spanish", label: "Spanish", emoji: "🇪🇸"),
        OnboardingOption(id: "french", label: "French", emoji: "🇫🇷"),
        OnboardingOption(id: "german", label: "German", emoji: "🇩🇪"),
        OnboardingOption(id: "italian", label: "Italian", emoji: "🇮🇹"),
        OnboardingOption(id: "hiragana", label: "Japanese", emoji: "🇯🇵"),
        OnboardingOption(id: "portuguese", label: "Portuguese", emoji: "🇵🇹"),
    ]

    static let levels: [OnboardingOption] = [
        OnboardingOption(id: "beginner", label: "Beginner", symbol: "cellularbars", level: 0.3),
        OnboardingOption(id: "intermediate", label: "Intermediate", symbol: "cellularbars", level: 0.6),
        OnboardingOption(id: "fluent", label: "Fluent", symbol: "cellularbars", level: 1),
    ]

    static let focus: [OnboardingOption] = [
        OnboardingOption(id: "words", label: "New words", symbol: "character.textbox"),
        OnboardingOption(id: "grammar", label: "Grammar", symbol: "text.word.spacing", tint: Theme.danger),
        OnboardingOption(id: "both", label: "Both", symbol: "graduationcap.fill"),
    ]

    static let habitAnswers: [OnboardingOption] = [
        OnboardingOption(id: "yes", label: "Yes, that's me", symbol: "heart", tint: Theme.accent),
        OnboardingOption(id: "no", label: "No, not so much", symbol: "xmark", tint: Theme.accent),
    ]

    static let habits: [HabitQuestion] = [
        HabitQuestion(id: "habit.forget", text: "Do you forget things you learned only a week ago?"),
        HabitQuestion(id: "habit.cram", text: "Is it hard to keep all your notes and words in one place?"),
        HabitQuestion(id: "habit.time", text: "Would you like to recall new words faster when you need them?"),
    ]
}
