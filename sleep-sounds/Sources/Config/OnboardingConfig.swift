import Foundation

/// The onboarding flow, in order. Question and option ids feed `NightPlanner`, so keep them in
/// step when you edit the copy. Every page's words live here; the views only lay them out.
enum OnboardingConfig {
    /// Social proof. These are placeholders in your own voice: swap in real reviews when you have them.
    static let quotes: [Quote] = [
        Quote(text: "Rain on the roof and a fan, faded out after forty minutes. I was gone before it ended.", author: "A light sleeper"),
        Quote(text: "The brown noise covers the street outside. First full night in weeks.", author: "A city flat"),
        Quote(text: "I make a new mix every few nights. The timer is the part I can't do without.", author: "A night owl"),
    ]

    /// The four cards around the loader ring. Facts about the app, not claims about results.
    static let stats: [StatCard] = [
        StatCard(value: "\(SoundLibrary.all.count)", label: "sounds to mix"),
        StatCard(value: "\(SoundLibrary.maxPerMix)", label: "sounds in one mix"),
        StatCard(value: "\(MixLibrary.all.count)", label: "mixes made for tonight"),
        StatCard(value: "0", label: "accounts or ads"),
    ]

    static let welcomeFootnote = "Already subscribed?"

    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            title: "Welcome",
            body: "Let's set up your first night of slow, quiet sleep.",
            kind: .welcome
        ),
        OnboardingStep(
            id: "proof",
            kicker: "Made for slow, quiet nights",
            title: "Sound you can shape to your room",
            body: "",
            kind: .socialProof
        ),
        OnboardingStep(
            id: "before-after",
            title: "A sleep routine changes the week",
            body: "The same sounds at the same time tell your body the day is over.",
            kind: .beforeAfter
        ),
        OnboardingStep(
            id: "satisfaction",
            title: "How satisfied are you with your sleep?",
            body: "",
            kind: .question(OnboardingQuestion(id: "satisfaction", options: [
                OnboardingOption(id: "very-satisfied", label: "Very satisfied", symbol: "face.smiling"),
                OnboardingOption(id: "neutral", label: "Neutral", symbol: "minus.circle"),
                OnboardingOption(id: "unsatisfied", label: "Unsatisfied", symbol: "cloud"),
                OnboardingOption(id: "very-unsatisfied", label: "Very unsatisfied", symbol: "cloud.bolt"),
            ]))
        ),
        OnboardingStep(
            id: "reinforcement",
            title: "Don't worry, we're here to help",
            body: "A steady bedtime sound makes falling asleep easier night after night. Give it a week.",
            kind: .reinforcement
        ),
        OnboardingStep(
            id: "goals",
            title: "What can we help you with?",
            body: "Pick as many as you like.",
            kind: .question(OnboardingQuestion(id: "goals", options: [
                OnboardingOption(id: "fall-asleep", label: "Fall asleep faster", art: "icon-rain"),
                OnboardingOption(id: "sleep-all-night", label: "Sleep all night", art: "icon-fan"),
                OnboardingOption(id: "relax", label: "Relax and unwind", art: "icon-ocean"),
                OnboardingOption(id: "tinnitus", label: "Mask ringing ears", art: "icon-pink-noise"),
                OnboardingOption(id: "kids", label: "Help my kids sleep", art: "icon-purr"),
                OnboardingOption(id: "stress", label: "Release stress", art: "icon-singing-bowl"),
                OnboardingOption(id: "mornings", label: "Easier mornings", art: "icon-chimes"),
                OnboardingOption(id: "focus", label: "Focus", art: "icon-brown-noise"),
            ], allowsMany: true))
        ),
        OnboardingStep(
            id: "hours",
            title: "How many hours of sleep are you getting?",
            body: "",
            kind: .question(OnboardingQuestion(id: "hours", options: [
                OnboardingOption(id: "under-5", label: "Less than 5 hours", symbol: "circle.dotted"),
                OnboardingOption(id: "5", label: "5 hours", symbol: "circle.lefthalf.filled"),
                OnboardingOption(id: "6", label: "6 hours", symbol: "circle.bottomrighthalf.pattern.checkered"),
                OnboardingOption(id: "7-plus", label: "More than 7 hours", symbol: "circle.fill"),
            ]))
        ),
        OnboardingStep(
            id: "sex",
            kicker: "Hormones can shape sleep patterns",
            title: "Which option describes you?",
            body: "",
            kind: .question(OnboardingQuestion(id: "sex", options: [
                OnboardingOption(id: "female", label: "Female"),
                OnboardingOption(id: "male", label: "Male"),
                OnboardingOption(id: "unsaid", label: "Prefer not to say"),
            ]))
        ),
        OnboardingStep(
            id: "age",
            kicker: "Sleep needs change as we age",
            title: "Which age group are you in?",
            body: "",
            kind: .question(OnboardingQuestion(id: "age", options: [
                OnboardingOption(id: "18-24", label: "18 to 24"),
                OnboardingOption(id: "25-34", label: "25 to 34"),
                OnboardingOption(id: "35-44", label: "35 to 44"),
                OnboardingOption(id: "45-54", label: "45 to 54"),
                OnboardingOption(id: "55-plus", label: "55 or older"),
            ]))
        ),
        OnboardingStep(
            id: "schedule",
            kicker: "Your routine shapes your nights",
            title: "Which sleep schedule is closest to yours?",
            body: "",
            kind: .question(OnboardingQuestion(id: "schedule", options: [
                OnboardingOption(id: "standard", label: "Standard", detail: "Asleep at night, up in the morning", symbol: "moon"),
                OnboardingOption(id: "shift", label: "Shift work", detail: "Nights, early starts or rotating shifts", symbol: "clock.arrow.2.circlepath"),
                OnboardingOption(id: "irregular", label: "Irregular", detail: "It changes from day to day", symbol: "shuffle"),
            ]))
        ),
        OnboardingStep(
            id: "goal-ruler",
            title: "How long would you like to sleep?",
            body: "Most adults need between 7 and 9 hours. You can change this later in your profile.",
            kind: .goalRuler
        ),
        OnboardingStep(
            id: "fact",
            kicker: "Did you know?",
            title: "Steady sound covers the noises that wake you",
            body: "A sudden sound stands out against silence. Under a steady bed of noise the same sound is far less likely to pull you out of sleep.",
            kind: .fact
        ),
        OnboardingStep(
            id: "feature-sounds",
            kicker: "Sleep sounds",
            title: "Drift off to the sounds you love",
            body: "Rain, waves, fire, fans and soft tones, each at its own level. Try the slider.",
            kind: .feature(.sounds)
        ),
        OnboardingStep(
            id: "feature-mixes",
            kicker: "Mixes for tonight",
            title: "Ready-made mixes, or your own",
            body: "Start from a scene, change any level, and save it for tomorrow.",
            kind: .feature(.mixes)
        ),
        OnboardingStep(
            id: "feature-timer",
            kicker: "Timer and night log",
            title: "It fades out once you are asleep",
            body: "Set a timer and the mix lowers slowly, then stops. Each night is kept so you can see your week.",
            kind: .feature(.timer)
        ),
        OnboardingStep(
            id: "loader",
            title: "Preparing your sleep plan",
            body: "",
            kind: .loader
        ),
    ]

    /// After the paywall: Dozy's scripted welcome. Each line is one bubble.
    static let tourGreeting = [
        "Hi, I'm Dozy. I keep the night quiet around here.",
        "Want a quick look at what's inside?",
    ]
    static let tourOverview = [
        "Home has mixes picked for tonight and every shelf of sounds.",
        "Tap sounds on Sounds to layer them. The bar above the tabs opens your mix, where every sound has its own slider.",
        "Sleep shows the clock and starts a mix with its timer. Insights keeps your week.",
    ]
    static let tourQuestion = "Where would you like to start?"

    /// The last question, stored on the device only.
    static let source = OnboardingQuestion(id: "source", options: [
        OnboardingOption(id: "tv", label: "TV", symbol: "tv"),
        OnboardingOption(id: "instagram", label: "Instagram", symbol: "camera"),
        OnboardingOption(id: "facebook", label: "Facebook", symbol: "person.2"),
        OnboardingOption(id: "app-store", label: "App Store", symbol: "bag"),
        OnboardingOption(id: "youtube", label: "YouTube", symbol: "play.rectangle"),
        OnboardingOption(id: "friend", label: "Friend or family", symbol: "heart"),
        OnboardingOption(id: "search", label: "Web search", symbol: "magnifyingglass"),
        OnboardingOption(id: "tiktok", label: "TikTok", symbol: "music.note"),
        OnboardingOption(id: "other", label: "Other", symbol: "ellipsis"),
    ])
}
