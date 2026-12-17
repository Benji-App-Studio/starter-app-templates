import Foundation

/// The eight onboarding steps, in the reference's order, with our own wording. Answers drive the
/// app: areas order the library and workout, the daily goal sets the workout length, and the
/// "uncover" answer picks the recommended self-check.
enum OnboardingConfig {
    static let goalID = "goal"
    static let uncoverID = "uncover"
    static let areasID = "areas"
    static let genderID = "gender"
    static let ageID = "age"
    static let dailyGoalID = "dailyGoal"
    static let discoveryID = "discovery"

    /// "Welcome to Brightwit, your brain training app", with the name in the accent.
    static let welcomeLead = "Welcome to "
    static let welcomeAccent = "Brightwit"
    static let welcomeTail = ", your brain training app"
    static let welcomeFacts: [WelcomeFact] = [
        WelcomeFact(value: "6", label: "brain games"),
        WelcomeFact(value: "4", label: "self-checks"),
        WelcomeFact(value: "3 to 5", label: "games a day"),
    ]
    /// Under the title of every single-choice and multi-choice question.
    static let singleHint = "Pick one"
    static let multiHint = "Pick all that apply"
    static let wheelHint = "Scroll to your range"

    static let steps: [OnboardingStep] = [
        OnboardingStep(id: goalID, kind: .single, title: "What is your main goal?", options: [
            OnboardingOption(id: "fitness", title: "Brain fitness", symbol: "brain.head.profile"),
            OnboardingOption(id: "skills", title: "Test my skills", symbol: "chart.bar.fill"),
            OnboardingOption(id: "fun", title: "Fun and relaxation", symbol: "face.smiling"),
            OnboardingOption(id: "other", title: "Something else", symbol: "ellipsis"),
        ]),
        OnboardingStep(id: uncoverID, kind: .multi, title: "What would you like to uncover about yourself?",
                       subtitle: "Pick all that apply. We'll suggest a self-check.", options: [
            OnboardingOption(id: "reasoning", title: "How I reason", symbol: "brain.head.profile"),
            OnboardingOption(id: "focus", title: "How steady my focus is", symbol: "scope"),
            OnboardingOption(id: "memory", title: "How my memory holds up", symbol: "square.stack.3d.up"),
            OnboardingOption(id: "stress", title: "How heavy my mental load is", symbol: "cloud.sun"),
        ]),
        OnboardingStep(id: areasID, kind: .multi, title: "Which areas would you like to improve?",
                       subtitle: "Your games and workouts start with these.",
                       options: SkillCategory.allCases.map {
                           OnboardingOption(id: $0.rawValue, title: $0.areaTitle, symbol: $0.symbol)
                       }),
        OnboardingStep(id: genderID, kind: .single, title: "Select your gender", options: [
            OnboardingOption(id: "male", title: "Male", symbol: nil),
            OnboardingOption(id: "female", title: "Female", symbol: nil),
            OnboardingOption(id: "other", title: "Other", symbol: nil),
            OnboardingOption(id: "none", title: "Prefer not to say", symbol: nil),
        ]),
        OnboardingStep(id: ageID, kind: .wheel, title: "Select your age", options: [
            OnboardingOption(id: "13-17", title: "13–17", symbol: nil),
            OnboardingOption(id: "18-24", title: "18–24", symbol: nil),
            OnboardingOption(id: "25-34", title: "25–34", symbol: nil),
            OnboardingOption(id: "35-44", title: "35–44", symbol: nil),
            OnboardingOption(id: "45-60", title: "45–60", symbol: nil),
            OnboardingOption(id: "60+", title: "60+", symbol: nil),
        ]),
        OnboardingStep(id: dailyGoalID, kind: .single, title: "Set your daily goal",
                       subtitle: "You can change it any time.", options: [
            OnboardingOption(id: "5", title: "5 min a day", subtitle: "Regular, 3 games", symbol: "tortoise.fill"),
            OnboardingOption(id: "10", title: "10 min a day", subtitle: "Focused, 4 games", symbol: "hare.fill"),
            OnboardingOption(id: "20", title: "20 min a day", subtitle: "Intensive, 5 games", symbol: "flame.fill"),
        ]),
        OnboardingStep(id: discoveryID, kind: .single, title: "How did you discover Brightwit?", options: [
            OnboardingOption(id: "social", title: "Facebook or Instagram", symbol: nil),
            OnboardingOption(id: "tiktok", title: "TikTok", symbol: nil),
            OnboardingOption(id: "otherApp", title: "An ad in another app", symbol: nil),
            OnboardingOption(id: "appStore", title: "App Store search", symbol: nil),
            OnboardingOption(id: "web", title: "Web search", symbol: nil),
            OnboardingOption(id: "friend", title: "Friend or family", symbol: nil),
            OnboardingOption(id: "other", title: "Other", symbol: nil),
        ]),
    ]
}
