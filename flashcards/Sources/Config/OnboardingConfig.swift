import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    var symbol: String?
    var emoji: String?
}

struct HabitQuestion: Hashable {
    let id: String
    let text: String
}

/// Copy and choices for onboarding. Answers are stored in `AppModel.answers` under these ids.
enum OnboardingConfig {
    static let goals: [OnboardingOption] = [
        OnboardingOption(id: "languages", label: "Learn languages", emoji: "🗣️"),
        OnboardingOption(id: "exam", label: "Prepare for an exam", emoji: "🎓"),
        OnboardingOption(id: "other", label: "Something else", emoji: "✨"),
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
        OnboardingOption(id: "beginner", label: "Beginner", symbol: "leaf"),
        OnboardingOption(id: "intermediate", label: "Intermediate", symbol: "chart.bar"),
        OnboardingOption(id: "fluent", label: "Fluent", symbol: "star"),
    ]

    static let focus: [OnboardingOption] = [
        OnboardingOption(id: "words", label: "New words", symbol: "textformat.abc"),
        OnboardingOption(id: "grammar", label: "Grammar", symbol: "text.book.closed"),
        OnboardingOption(id: "both", label: "Both", symbol: "square.stack.3d.up"),
    ]

    static let habits: [HabitQuestion] = [
        HabitQuestion(id: "habit.forget", text: "Do you often forget things you learned a week ago?"),
        HabitQuestion(id: "habit.cram", text: "Do you tend to cram right before a test?"),
        HabitQuestion(id: "habit.time", text: "Could 10 minutes a day fit into your routine?"),
    ]
}
