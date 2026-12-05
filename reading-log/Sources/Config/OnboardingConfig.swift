import Foundation

/// The onboarding flow, in order. Sixteen steps plus the paywall and the one-time offer, which
/// sit after the plan exactly where the reference puts them. Edit the words here; keep the ids,
/// because the plan page and the app read the answers by id.
nonisolated enum OnboardingConfig {
    static let defaultYearlyBooks = 10
    static let defaultDailyMinutes = 60
    /// 8:00 PM on Monday to Thursday and Saturday, as a starting point.
    static let defaultWeekdays: Set<Int> = [2, 3, 4, 5, 7]
    static let defaultHour = 20

    static let welcomeTitle = "Welcome to \(AppConfig.name)"
    static let welcomeBody = "Track your reading and read more books. Every day."
    static let welcomeFactsTitle = "Made for readers who want:"
    static let welcomeFacts: [(symbol: String, text: String)] = [
        (symbol: "timer", text: "A timer for every reading session"),
        (symbol: "books.vertical", text: "Shelves for what you read, and what's next"),
        (symbol: "lock", text: "Everything kept on your phone"),
    ]

    static let steps: [OnboardingStep] = [
        OnboardingStep(id: "welcome", kind: .welcome),
        OnboardingStep(id: "goals", kind: .choice(options: [
            OnboardingOption(id: "track", title: "Track the books I read"),
            OnboardingOption(id: "stats", title: "See my reading stats and progress"),
            OnboardingOption(id: "finish", title: "Read and finish more books"),
            OnboardingOption(id: "habit", title: "Build a daily reading habit"),
            OnboardingOption(id: "slump", title: "Get out of a reading slump"),
            OnboardingOption(id: "remember", title: "Remember what I read"),
        ], multi: true), question: "What do you want to achieve with {app}?"),
        OnboardingStep(id: "relationship", kind: .choice(options: [
            OnboardingOption(id: "starting", title: "I'm just getting started"),
            OnboardingOption(id: "occasional", title: "I read occasionally but inconsistently"),
            OnboardingOption(id: "slump", title: "I'm in a reading slump"),
            OnboardingOption(id: "regular", title: "I read regularly"),
            OnboardingOption(id: "avid", title: "I'm an avid reader"),
        ], multi: false), question: "What best describes your relationship with reading?"),
        OnboardingStep(id: "level", kind: .choice(options: [
            OnboardingOption(id: "beginner", title: "Beginner", subtitle: "I read slowly and usually one book at a time"),
            OnboardingOption(id: "intermediate", title: "Intermediate", subtitle: "I read regularly and sometimes multiple books"),
            OnboardingOption(id: "advanced", title: "Advanced", subtitle: "I read quickly and often several books at once"),
        ], multi: false), question: "What's your reading level?"),
        OnboardingStep(id: "obstacle", kind: .choice(options: [
            OnboardingOption(id: "consistent", title: "I struggle to stay consistent"),
            OnboardingOption(id: "distracted", title: "I get distracted easily"),
            OnboardingOption(id: "time", title: "I can't find time"),
            OnboardingOption(id: "overwhelmed", title: "I feel overwhelmed by my reading list"),
            OnboardingOption(id: "next", title: "I don't know what to read next"),
            OnboardingOption(id: "finishing", title: "I struggle to finish books"),
        ], multi: false), question: "Biggest obstacle in forming a reading habit?"),
        OnboardingStep(id: "difficulty", kind: .choice(options: [
            OnboardingOption(id: "forget", title: "I forget what I read"),
            OnboardingOption(id: "motivation", title: "I struggle to stay motivated"),
            OnboardingOption(id: "focus", title: "I lose focus while reading"),
            OnboardingOption(id: "characters", title: "I forget characters and plot"),
            OnboardingOption(id: "words", title: "I don't know certain words"),
            OnboardingOption(id: "place", title: "I lose track of where I left off"),
        ], multi: false), question: "What makes reading difficult for you?"),
        OnboardingStep(id: "yearlyBooks", kind: .stepper(.yearlyBooks), question: "How many books do you want to read in a year?"),
        OnboardingStep(id: "dailyMinutes", kind: .stepper(.dailyMinutes), question: "How much do you want to read per day?"),
        OnboardingStep(id: "schedule", kind: .schedule, question: "When do you want to read? Tap days and pick time."),
        OnboardingStep(id: "firstBook", kind: .firstBook, question: "What are you reading, or want to read next?", canSkip: true),
        OnboardingStep(id: "name", kind: .name,
                       question: "Hello! I'm {mascot}, I will help you in your reading journey! What's your name?", canSkip: true),
        OnboardingStep(id: "preparing", kind: .preparing),
        OnboardingStep(id: "plan", kind: .plan),
        OnboardingStep(id: "paywall", kind: .paywall),
        OnboardingStep(id: "offer", kind: .offer),
        OnboardingStep(id: "source", kind: .choice(options: [
            OnboardingOption(id: "appstore", title: "Search on App Store"),
            OnboardingOption(id: "friend", title: "Through a friend"),
            OnboardingOption(id: "google", title: "Search on Google"),
            OnboardingOption(id: "instagram", title: "Instagram or Facebook"),
            OnboardingOption(id: "tiktok", title: "TikTok"),
            OnboardingOption(id: "bookclub", title: "A book club"),
            OnboardingOption(id: "other", title: "Other"),
        ], multi: false), question: "How did you hear about us?"),
        OnboardingStep(id: "age", kind: .choice(options: [
            OnboardingOption(id: "13-17", title: "13-17"),
            OnboardingOption(id: "18-24", title: "18-24"),
            OnboardingOption(id: "25-34", title: "25-34"),
            OnboardingOption(id: "35-44", title: "35-44"),
            OnboardingOption(id: "45-54", title: "45-54"),
            OnboardingOption(id: "55+", title: "55+"),
        ], multi: false), question: "What is your age?", canSkip: true),
        OnboardingStep(id: "invite", kind: .invite, canSkip: true),
    ]

    static let preparingLines = ["Analyzing your answers", "Mapping your reader profile", "Preparing your reading plan"]

    static let inviteTitle = "Invite friends and family"
    static let inviteBody = "Reading is so much better with friends. Invite them to \(AppConfig.name) and build a reading habit together!"
    static let inviteMessage = "I'm tracking my reading with \(AppConfig.name). Read along with me!"

    // MARK: Plan page copy, keyed by answer id

    /// The reading level the plan says the reader is heading for.
    static let nextLevel: [String: String] = [
        "beginner": "Intermediate",
        "intermediate": "Advanced",
        "advanced": "Voracious",
    ]

    /// For each obstacle: how the app helps, and the short badge under it.
    static let obstacleHelp: [String: (text: String, badge: String, symbol: String)] = [
        "consistent": ("A daily goal and a streak give every day a small, clear finish line.", "A streak worth keeping", "flame"),
        "distracted": ("The session timer is one screen with one job. Start it and the book is all there is.", "Focused reading sessions", "stopwatch"),
        "time": ("Short sessions count. Your schedule is already set, so reading has its own slot in the day.", "A plan that fits around your life", "calendar"),
        "overwhelmed": ("Shelves split the pile into what you're reading now and what can wait.", "One book at a time", "books.vertical"),
        "next": ("Your To Read shelf keeps every book you mean to get to, ready when you finish one.", "Your next book is waiting", "bookmark"),
        "finishing": ("Seeing the pages left and the time it will take makes the last chapters feel close.", "Progress you can see", "chart.bar"),
    ]

    static let difficultyHelp: [String: (text: String, badge: String, symbol: String)] = [
        "forget": ("Save quotes and thoughts while you read. A book's notes stay with the book.", "Notes for every book", "quote.opening"),
        "motivation": ("Leaves, levels and achievements mark every hour you put in.", "Small wins, often", "leaf"),
        "focus": ("The session timer and reading goals give your reading time a clear purpose and boundary.", "Focused reading sessions", "stopwatch"),
        "characters": ("Keep a cast list for each book, with a line on who is who.", "Characters at a glance", "person.2"),
        "words": ("Write down new words with their meaning and see one again every day.", "Your own word list", "character.book.closed"),
        "place": ("Every session ends with the page you reached, so you always know where to start.", "Always on the right page", "bookmark"),
    ]

    /// The closing recommendation, by the first goal picked.
    static let recommendations: [String: (text: String, headline: String)] = [
        "track": ("You want a record of your reading. Log each book as you start it and the shelves build themselves.",
                  "Every book you read, in one place"),
        "stats": ("You want to see your progress. Time your sessions and the charts fill in on their own.",
                  "Your reading, measured by you"),
        "finish": ("You want to finish more books. Tracking your progress page by page keeps the end of the book in sight.",
                   "Track every session to see each book through"),
        "habit": ("You want a daily habit. Start with the goal you set, at the time you chose, and keep the streak alive.",
                  "One session a day builds the habit"),
        "slump": ("You want out of a slump. Pick a short book, set a small goal and let the timer do the counting.",
                  "Small sessions bring reading back"),
        "remember": ("You want to remember what you read. Add a quote or a thought before you close the book.",
                     "Write one thing down every session"),
    ]
    static let defaultRecommendation = (text: "Time your reading and watch the pages add up.", headline: "Track every session")
}
