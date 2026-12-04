import Foundation

/// Every word of onboarding, in order. The swipe cards point at test ids in `TestCatalog`.
enum OnboardingConfig {
    static let welcomeTitle = "Create your space"
    static let welcomeBody = "This allows to save your insights and personalize your journey."
    static let welcomeButton = "Get started"

    static let profileTitle = "Create profile"
    static let namePlaceholder = "Name"
    static let profileButton = "Create profile"
    static let profileCreated = "Profile created"

    static let ageTitle = "Select your age"
    static let ages = ["under 18", "18-24", "25-34", "35-44", "45-54", "55-64", "65+"]

    static let testsTitle = "Choose tests that pique your interest!"
    static let testsBody = "Your favorites will wait for you in the app when you're ready for self-discovery."
    static let swipeTests = ["personality", "childhood", "love", "focus"]

    static let valueTitle = "What is your personality type?"
    static let valueRows: [(statement: String, answer: Bool)] = [
        ("Food is not a great passion for me", false),
        ("I am a perfectionist", true),
        ("I get irritable when I'm tired", true),
    ]
    static let valuePill = "Find tests you liked on the Tests page"
    static let valueHeadline = "Take tests to know yourself better"

    static let notifyAlert = "\(AppConfig.name) wants to send you notifications"
    static let notifyPointer = "Choose it!"
    static let notifyTitle = "Turn on notifications to stay tuned"
    static let notifyBody = "You'll get gentle reminders and keep up with your routine."

    static let guideTitle = "Free trial guide"
    static let reminderDaysBefore = 2

    static let next = "Next"
    static let `continue` = "Continue"
    /// The dots run across the swipe cards and the four pages after them.
    static let dotCount = swipeTests.count + 4
}
