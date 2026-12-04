import Foundation

/// Every line of onboarding copy and every option, so a non-coder can edit the flow here. The app
/// name always comes from `AppConfig.name`. Claims stay neutral: no user counts, ratings or results.
enum OnboardingConfig {
    // MARK: Welcome and feature tour

    static let tagline = "Lift. Rank up. Repeat."
    static let getStarted = "Get started"
    static let restore = "I already subscribe"
    static let next = "Next"
    static let skip = "Skip"
    static let letsGo = "Let's go"
    static let continueTitle = "Continue"
    static let soundsGood = "Sounds good"
    static let gotIt = "Got it"

    static let featureTitles: [OnboardingStep: String] = [
        .featureRanks: "Reach your goals by climbing the ranks",
        .featureBody: "See how every muscle stacks up",
        .featurePlan: "Grow faster with a plan built around you",
        .featureAllInOne: "Workouts and meals, in one place",
    ]

    // MARK: Getting to know you

    static var hello: String { "Hi, I'm Kip. I'll be your training buddy at \(AppConfig.name)." }
    static let intro = "A few quick questions and we can get going."

    static let nameBubble = "What should I call you?"
    static let nameTitle = "Your name"
    static let namePlaceholder = "Name"
    static let nameCaption = "You can change it later in your profile."

    static func experience(name: String) -> OnboardingQuestion {
        OnboardingQuestion(
            id: ProfileKey.experience,
            bubble: "Nice to meet you, \(name). How much have you trained before?",
            options: [
                OnboardingOption(id: "never", label: "I've never worked out"),
                OnboardingOption(id: "beginner", label: "Beginner", detail: "Tried it before"),
                OnboardingOption(id: "intermediate", label: "Intermediate", detail: "Train regularly"),
                OnboardingOption(id: "advanced", label: "Advanced", detail: "Years of lifting"),
            ]
        )
    }

    /// Option ids are `FitnessGoal` raw values.
    static let goal = OnboardingQuestion(
        id: ProfileKey.goal,
        bubble: "What's your top goal right now?",
        options: [
            OnboardingOption(id: FitnessGoal.buildMuscle.rawValue, label: "Build muscle", symbol: "dumbbell.fill"),
            OnboardingOption(id: FitnessGoal.loseWeight.rawValue, label: "Lose weight and get lean", symbol: "flame.fill"),
            OnboardingOption(id: FitnessGoal.consistency.rawValue, label: "Train more consistently", symbol: "calendar"),
            OnboardingOption(id: FitnessGoal.ranks.rawValue, label: "Climb the ranks", symbol: "trophy.fill"),
            OnboardingOption(id: FitnessGoal.stronger.rawValue, label: "Get stronger", symbol: "bolt.fill"),
        ],
        footnote: "You can change this any time."
    )

    static let rightPlaceTitle = "You're in the right place"
    static let rightPlaceLines: [FitnessGoal: String] = [
        .buildMuscle: "Log every set and the app shows you exactly when to add weight.",
        .loseWeight: "Training plus simple meal logging is a steady way to lean out.",
        .consistency: "Streaks, quests and reminders keep you showing up, week after week.",
        .ranks: "Every logged lift moves you toward the next crest.",
        .stronger: "Track your top sets and watch your estimated max climb.",
    ]
    static let rightPlaceTip = OnboardingTip(
        quote: "Write it down, beat it next time. That's the whole trick.",
        source: "Kip's tip"
    )

    static var commitTitle: String { "I will use \(AppConfig.name) to…" }
    static func commitLine(_ goal: FitnessGoal) -> String {
        "understand and improve my training and eating habits so that I can \(goal.phrase)."
    }
    static let commitIdle = "Tap and hold Kip to commit"
    static let commitHolding = "Keep holding"
    static let commitAlmost = "Almost there…"
    static let commitDone = "Committed"
    static let commitAction = "Commit"

    static let splashLead = "Welcome to"

    static let attribution = OnboardingQuestion(
        id: ProfileKey.attribution,
        bubble: "How did you hear about us?",
        options: [
            OnboardingOption(id: "friends", label: "Friends or family", symbol: "person.2.fill"),
            OnboardingOption(id: "tiktok", label: "TikTok", symbol: "music.note"),
            OnboardingOption(id: "instagram", label: "Instagram", symbol: "camera.fill"),
            OnboardingOption(id: "facebook", label: "Facebook", symbol: "hand.thumbsup.fill"),
            OnboardingOption(id: "youtube", label: "YouTube", symbol: "play.rectangle.fill"),
            OnboardingOption(id: "app-store", label: "App Store", symbol: "bag.fill"),
            OnboardingOption(id: "other", label: "Other", symbol: "ellipsis.circle.fill"),
        ]
    )

    static let otherApps = OnboardingQuestion(
        id: ProfileKey.otherApps,
        bubble: "Have you used other fitness apps before?",
        options: [
            OnboardingOption(id: "yes", label: "Yes", symbol: "hand.thumbsup.fill"),
            OnboardingOption(id: "no", label: "No", symbol: "hand.thumbsdown.fill"),
        ]
    )

    static var goodHandsBubble: String { "You're in good hands. \(AppConfig.name) is built for the long run." }
    static let goodHandsChartTitle = "Your progress"
    static var goodHandsSteady: String { AppConfig.name }
    static let goodHandsQuick = "Quick fix"
    static let goodHandsStart = "Month 1"
    static let goodHandsEnd = "Month 3"
    /// Neutral claim under the chart. Keep it general; do not add numbers you cannot back up.
    static let goodHandsLead = "Small, steady changes"
    static let goodHandsRest = "are easier to keep than crash plans."

    static let sex = OnboardingQuestion(
        id: ProfileKey.sex,
        bubble: "Right. Let's get the basics down.",
        title: "I am…",
        options: [
            OnboardingOption(id: Sex.male.rawValue, label: "Male", symbol: "♂"),
            OnboardingOption(id: Sex.female.rawValue, label: "Female", symbol: "♀"),
        ]
    )
}
