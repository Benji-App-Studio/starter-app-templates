import Foundation

/// The copy for the nine onboarding steps, in the reference's order. Edit the words here.
enum OnboardingConfig {
    static let launchQuote = ZenQuote(text: "Gratitude turns what we have into enough.", author: "Thankly")

    static let welcomeTitle = "Welcome to \(AppConfig.name)"
    static let welcomeSubtitle = "A gentle journal for gratitude, affirmations and the goals you dream about"
    static let welcomeExisting = "I already have a subscription"

    static let privacyTitle = "Made for you, kept with you"
    static let privacyPoints: [(symbol: String, title: String)] = [
        ("lock", "Your data stays on your phone"),
        ("person.crop.circle.badge.xmark", "No log-in required"),
        ("eye", "Nothing tracked, nothing sold"),
        ("sparkles", "Ad-free, always"),
    ]

    static let nameTitle = "Hello there! What should we call you?"
    static let namePlaceholder = "Your first name"

    static func newTitle(name: String) -> String {
        name.isEmpty ? "Are you new to gratitude journaling?" : "Hey \(name)! Are you new to gratitude journaling?"
    }
    static let newYes = "Yes, I'm just getting started"
    static let newNo = "No, I already keep a gratitude journal"

    static let reasonsTitle = "Why do you want to keep a gratitude journal?"
    static let focusTitle = "What do you want to feel more grateful for?"
    static let multiSubtitle = "Select the most relevant options"
    static let reasons = [
        "Cope with tough times",
        "Grow self-esteem",
        "Look after my mental health",
        "Feel grateful more often",
        "Ease stress and worry",
    ]

    static let benefitsTitle = "Great! Just 5 minutes of daily gratitude can help you"
    static let benefits: [(art: String, title: String, detail: String)] = [
        ("icon-sunflower", "Feel Happier", "You start noticing little blessings and find more and more to be grateful for."),
        ("icon-butterfly", "Think Positively", "It gets easier to see the brighter side and to support yourself on hard days."),
        ("icon-moon", "Sleep Calmer", "Ending the day on what went well leaves less room for worry at night."),
    ]

    static let remindersTitle = "Daily Grateful Reminders"
    static let remindersSubtitle = "These reminders help you make gratitude a habit."
    static let remindersFootnote = "Allow notifications on the next screen to set these reminders."

    static func readyTitle(name: String) -> String {
        name.isEmpty ? "You're all set!" : "You're all set, \(name)!"
    }
    static let readyPoints: [(art: String, title: String, detail: String)] = [
        ("icon-journal", "Build a Grateful Mindset", "with daily prompts and challenges"),
        ("icon-heart", "Practise Kind Self-Talk", "with \(AffirmationLibrary.totalCount) affirmations and your own"),
        ("icon-vision", "Picture Your Goals", "with vision boards of your own photos"),
        ("icon-star", "Stay Inspired", "with a daily quote, note and thought"),
    ]
}
