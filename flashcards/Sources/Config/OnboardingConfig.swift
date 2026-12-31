import SwiftUI

/// Copy and choices for onboarding. Answers are stored in `AppModel.answers` under these ids, and each
/// one changes something in the app.
enum OnboardingConfig {
    static let goalID = "goal"
    static let languageID = "language"
    static let levelID = "level"
    static let languageGoal = "languages"
    static let knowsSomeLevel = "some"

    static let goals: [OnboardingOption] = [
        OnboardingOption(id: languageGoal, label: "Words of a new language", symbol: "character.bubble.fill", tint: Theme.accent),
        OnboardingOption(id: "exam", label: "Things for an exam", symbol: "graduationcap.fill", tint: Theme.warning),
        OnboardingOption(id: "other", label: "Something else", symbol: "globe.europe.africa.fill", tint: Theme.success),
    ]

    /// The box that is picked for a goal without a language.
    static let suggestedDecks = ["exam": "words", "other": "flags"]

    static let languages: [OnboardingOption] = [
        OnboardingOption(id: "spanish", label: "Spanish", emoji: "🇪🇸"),
        OnboardingOption(id: "french", label: "French", emoji: "🇫🇷"),
        OnboardingOption(id: "german", label: "German", emoji: "🇩🇪"),
        OnboardingOption(id: "italian", label: "Italian", emoji: "🇮🇹"),
        OnboardingOption(id: "hiragana", label: "Japanese", emoji: "🇯🇵"),
        OnboardingOption(id: "portuguese", label: "Portuguese", emoji: "🇵🇹"),
    ]

    /// The level decides which side of the language cards comes first.
    static let levels: [OnboardingOption] = [
        OnboardingOption(id: "new", label: "I am starting out", detail: "You see the new word and remember the English", symbol: "leaf.fill", tint: Theme.success),
        OnboardingOption(id: knowsSomeLevel, label: "I know some already", detail: "You see the English and remember the word", symbol: "tree.fill", tint: Theme.success),
    ]

    static let hearsWords = "hears"
    static let likesSurprise = "surprise"
    static let typesAnswers = "types"

    static let habits: [HabitQuestion] = [
        HabitQuestion(id: hearsWords, text: "I remember a word better when I hear it", effect: "The speaker reads both sides", symbol: "ear.fill", cover: "chat"),
        HabitQuestion(id: likesSurprise, text: "I like it when I can't guess what comes next", effect: "Your cards are shuffled", symbol: "shuffle", cover: "art"),
        HabitQuestion(id: typesAnswers, text: "I want to write the answers, not just think them", effect: "Study opens with the keyboard", symbol: "keyboard.fill", cover: "code"),
    ]

    static let exampleWord = "Rainbow"
    static let exampleMeaning = "An arc of colors in the sky after rain"
    static let firstDeckName = "My first deck"
}
