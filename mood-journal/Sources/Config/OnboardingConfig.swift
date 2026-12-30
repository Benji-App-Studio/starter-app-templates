import Foundation

/// Every word of onboarding, in order. The swipe cards point at test ids in `TestCatalog`.
enum OnboardingConfig {
    static let welcomeTitle = "Create your space"
    static let welcomeBody = "This lets you save your insights and personalize your journey."
    static let welcomeButton = "Get started"

    static let profileTitle = "Create profile"
    static let namePlaceholder = "Name"
    static let profileButton = "Create profile"

    /// Said right after the person's name.
    static let moodTitle = "how do you feel right now?"
    static let moodBody = "Your first check-in. Any answer is a good one."

    static let ageTitle = "Select your age"
    static let ages = ["Under 18", "18-24", "25-34", "35-44", "45-54", "55-64", "65+"]

    static let testsTitle = "Choose tests that pique your interest!"
    static let testsBody = "Your favorites will wait for you in the app when you're ready for self-discovery."
    static let swipeTests = ["personality", "childhood", "love", "focus"]

    static let valueTitle = "What is your personality type?"
    static let valueRows: [(statement: String, answer: Bool)] = [
        ("I like to have a plan for the weekend", false),
        ("I am a perfectionist", true),
        ("I get irritable when I'm tired", true),
    ]
    static let valueHeadline = "Take tests to know yourself better"

    static let notifyAlert = "\(AppConfig.name) wants to send you notifications"
    static let notifyPointer = "Choose it!"
    static let notifyTitle = "One small nudge a day"
    static func notifyBody(time: String) -> String {
        "A reminder at \(time) to check in with yourself. Change the time or turn it off in Settings."
    }

    static let guideTitle = "Free trial guide"
    static let reminderDaysBefore = 2

    static let next = "Next"
    static let `continue` = "Continue"
}
