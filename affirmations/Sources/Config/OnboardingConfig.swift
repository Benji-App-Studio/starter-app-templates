import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    /// SF Symbol shown before the label, where the step uses icons.
    var symbol: String?
}

enum OnboardingKind: Hashable {
    case welcome
    /// One answer; picking it moves on. The value is the `Profile` key.
    case single(String)
    /// Any number of answers, at least `minimum`, then Continue.
    case multi(String, minimum: Int)
    case name
    case benefits
    case reminders
    case icon
    case theme
    case library
    case goals
}

struct OnboardingStep: Identifiable, Hashable {
    let id: String
    let kind: OnboardingKind
    /// ", {name}" is filled with the person's name, or dropped when there is none.
    let title: String
    let subtitle: String
    var options: [OnboardingOption] = []
    var canSkip = false

    func title(name: String) -> String {
        title.replacingOccurrences(of: ", {name}", with: name.isEmpty ? "" : ", \(name)")
    }
}

/// The onboarding flow, in order. A non-coder edits the words here; the screens read this list.
/// The system notification prompt (after "reminders") and the paywall follow the same order as the
/// flow this template is modelled on, 24 steps in all.
enum OnboardingConfig {
    static let welcomeTagline = "Change the way you talk to yourself, one line at a time"
    /// Lines from the library that fade through on the welcome page.
    static let welcomeLineIDs = ["self-love-001", "hard-days-003", "positive-thinking-002", "growth-001"]
    static let benefits: [Benefit] = [
        Benefit(symbol: "scope", text: "Keep your goals in view"),
        Benefit(symbol: "arrow.triangle.2.circlepath", text: "Answer harsh thoughts with kinder ones"),
        Benefit(symbol: "heart", text: "Feel steadier day to day"),
    ]
    static let goalsLimit = 250

    static let steps: [OnboardingStep] = [
        OnboardingStep(id: "welcome", kind: .welcome, title: "", subtitle: ""),
        OnboardingStep(id: "heard", kind: .single("heard"), title: "How did you find \(AppConfig.name)?", subtitle: "Pick one to continue", options: [
            OnboardingOption(id: "tiktok", label: "TikTok"),
            OnboardingOption(id: "instagram", label: "Instagram"),
            OnboardingOption(id: "facebook", label: "Facebook"),
            OnboardingOption(id: "friend", label: "A friend or family"),
            OnboardingOption(id: "search", label: "Web search"),
            OnboardingOption(id: "store", label: "App Store"),
            OnboardingOption(id: "other", label: "Other"),
        ]),
        OnboardingStep(id: "name", kind: .name, title: "What should we call you?", subtitle: "Your name appears in some of your affirmations", canSkip: true),
        OnboardingStep(id: "age", kind: .single("age"), title: "How old are you?", subtitle: "Your age helps us pick topics that fit", options: [
            OnboardingOption(id: "13-17", label: "13 to 17"),
            OnboardingOption(id: "18-24", label: "18 to 24"),
            OnboardingOption(id: "25-34", label: "25 to 34"),
            OnboardingOption(id: "35-44", label: "35 to 44"),
            OnboardingOption(id: "45-54", label: "45 to 54"),
            OnboardingOption(id: "55+", label: "55+"),
        ], canSkip: true),
        OnboardingStep(id: "gender", kind: .single("gender"), title: "Which fits you best, {name}?", subtitle: "A few affirmations are written for women or for men", options: [
            OnboardingOption(id: "female", label: "Female"),
            OnboardingOption(id: "male", label: "Male"),
            OnboardingOption(id: "other", label: "Other"),
            OnboardingOption(id: "none", label: "Prefer not to say"),
        ]),
        OnboardingStep(id: "zodiac", kind: .single("zodiac"), title: "What's your star sign?", subtitle: "It adds a few lines written for your sign", options: ZodiacSign.allCases.map {
            OnboardingOption(id: $0.rawValue, label: $0.title)
        }, canSkip: true),
        OnboardingStep(id: "belief", kind: .single("belief"), title: "Are you religious?", subtitle: "So your affirmations fit what you believe", options: [
            OnboardingOption(id: "yes", label: "Yes"),
            OnboardingOption(id: "no", label: "No"),
            OnboardingOption(id: "spiritual", label: "Spiritual, not religious"),
        ], canSkip: true),
        OnboardingStep(id: "relationship", kind: .single("relationship"), title: "Affirmations that fit your love life", subtitle: "Choose the one that describes it best", options: [
            OnboardingOption(id: "happy", label: "In a happy relationship"),
            OnboardingOption(id: "complicated", label: "It's complicated"),
            OnboardingOption(id: "open", label: "Single and open to meeting someone"),
            OnboardingOption(id: "breakup", label: "Going through a breakup"),
            OnboardingOption(id: "single", label: "Happily single"),
            OnboardingOption(id: "none", label: "Not interested in this topic"),
        ], canSkip: true),
        OnboardingStep(id: "familiarity", kind: .single("familiarity"), title: "How well do you know affirmations, {name}?", subtitle: "We set the pace to match", options: [
            OnboardingOption(id: "new", label: "They're new to me"),
            OnboardingOption(id: "some", label: "I've tried them now and then"),
            OnboardingOption(id: "regular", label: "I use them regularly"),
        ]),
        OnboardingStep(id: "benefits", kind: .benefits, title: "What a daily affirmation habit can do", subtitle: ""),
        OnboardingStep(id: "minutes", kind: .single("minutes"), title: "How much time will you give it each day?", subtitle: "You can change this later", options: [
            OnboardingOption(id: "1", label: "1 minute a day"),
            OnboardingOption(id: "3", label: "3 minutes a day"),
            OnboardingOption(id: "10", label: "10 minutes a day"),
        ]),
        OnboardingStep(id: "reminders", kind: .reminders, title: "Affirmations through your day", subtitle: "A few gentle reminders keep the habit going"),
        OnboardingStep(id: "icon", kind: .icon, title: "Which icon do you like best?", subtitle: "It becomes \(AppConfig.name)'s icon on your Home Screen"),
        OnboardingStep(id: "theme", kind: .theme, title: "Which theme will you start with?", subtitle: "There are more inside, and you can make your own later"),
        OnboardingStep(id: "library", kind: .library, title: "Your library is ready", subtitle: "\(AffirmationLibrary.all.count) affirmations across \(LibraryCategory.all.count) topics, all stored on your phone", canSkip: true),
        OnboardingStep(id: "mood", kind: .single("mood"), title: "How have you been feeling lately, {name}?", subtitle: "Pick a mood so the first lines meet you there", options: [
            OnboardingOption(id: "awesome", label: "Awesome", symbol: "mood:1"),
            OnboardingOption(id: "good", label: "Good", symbol: "mood:0.55"),
            OnboardingOption(id: "neutral", label: "Neutral", symbol: "mood:0"),
            OnboardingOption(id: "bad", label: "Bad", symbol: "mood:-0.55"),
            OnboardingOption(id: "terrible", label: "Terrible", symbol: "mood:-1"),
            OnboardingOption(id: "other", label: "Other", symbol: "mood:0.25"),
        ]),
        OnboardingStep(id: "reasons", kind: .multi("reasons", minimum: 0), title: "What's behind that feeling?", subtitle: "You can pick more than one", options: [
            OnboardingOption(id: "family", label: "Family", symbol: "house"),
            OnboardingOption(id: "health", label: "Health", symbol: "heart.text.square"),
            OnboardingOption(id: "friends", label: "Friends", symbol: "person.2"),
            OnboardingOption(id: "love", label: "Love", symbol: "heart"),
            OnboardingOption(id: "work", label: "Work", symbol: "briefcase"),
            OnboardingOption(id: "other", label: "Other", symbol: "ellipsis"),
        ]),
        OnboardingStep(id: "topics", kind: .multi("topics", minimum: 1), title: "What would you like to work on?", subtitle: "Pick at least one. These shape your General feed", options: LibraryCategory.topics.map {
            OnboardingOption(id: $0.id, label: $0.title, symbol: topicSymbols[$0.id])
        }),
        OnboardingStep(id: "practices", kind: .multi("practices", minimum: 0), title: "How do you look after your mind?", subtitle: "Select all that fit", options: [
            OnboardingOption(id: "therapy", label: "Therapy"),
            OnboardingOption(id: "nature", label: "Time in nature"),
            OnboardingOption(id: "meditation", label: "Meditation"),
            OnboardingOption(id: "community", label: "People who support me"),
            OnboardingOption(id: "exercise", label: "Movement and good food"),
            OnboardingOption(id: "journaling", label: "Journaling"),
        ], canSkip: true),
        OnboardingStep(id: "accepting", kind: .multi("accepting", minimum: 0), title: "What are you learning to accept about yourself?", subtitle: "Select all that fit", options: [
            OnboardingOption(id: "imperfections", label: "My imperfections"),
            OnboardingOption(id: "beliefs", label: "My limiting beliefs"),
            OnboardingOption(id: "needs", label: "My emotional needs"),
            OnboardingOption(id: "circumstances", label: "My circumstances"),
            OnboardingOption(id: "past", label: "My past choices"),
        ], canSkip: true),
        OnboardingStep(id: "goals", kind: .goals, title: "What are your goals right now?", subtitle: "Write them in your own words. They close each practice session", canSkip: true),
        OnboardingStep(id: "achieve", kind: .multi("achieve", minimum: 1), title: "What do you want to achieve?", subtitle: "Pick at least one to see affirmations that point there", options: [
            OnboardingOption(id: "confident", label: "Feel more self-confident"),
            OnboardingOption(id: "growth", label: "Grow as a person"),
            OnboardingOption(id: "present", label: "Be more present and enjoy life"),
            OnboardingOption(id: "love-myself", label: "Learn to love myself"),
            OnboardingOption(id: "mindset", label: "Build a positive mindset"),
            OnboardingOption(id: "mental-health", label: "Look after my mental health"),
        ]),
    ]

    static let topicSymbols: [String: String] = [
        "stress-anxiety": "wind", "gratitude": "hands.clap", "love": "heart", "self-love": "heart.circle",
        "body": "figure.arms.open", "positive-thinking": "sun.max", "happiness": "face.smiling", "growth": "leaf",
    ]
}
