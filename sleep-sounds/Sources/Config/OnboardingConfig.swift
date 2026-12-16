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
        StatCard(symbol: "zzz", value: "\(SoundLibrary.all.count)", label: "sounds to mix"),
        StatCard(symbol: "slider.horizontal.3", value: "\(SoundLibrary.maxPerMix)", label: "sounds in one mix"),
        StatCard(symbol: "moon.stars.fill", value: "\(MixLibrary.all.count)", label: "mixes made for tonight"),
        StatCard(symbol: "hand.raised.fill", value: "0", label: "accounts or ads"),
    ]

    /// The laurel at the top of the loader, and the line under it.
    static let loaderBadge = "MADE FOR\nQUIET NIGHTS"
    static let loaderHeadline = "Everything you need for a slow, quiet night"

    /// The sample night on the timer page: what the app keeps, in order.
    static let nightLog: [NightLogLine] = [
        NightLogLine(symbol: "play.fill", label: "Rainy window started", time: "10:48 PM"),
        NightLogLine(symbol: "timer", label: "Timer set for 45 min", time: "10:48 PM"),
        NightLogLine(symbol: "speaker.wave.1.fill", label: "Fading out", time: "11:28 PM"),
        NightLogLine(symbol: "moon.zzz.fill", label: "Quiet until morning", time: "11:33 PM"),
    ]

    static let welcomeFootnote = "Already subscribed?"

    static let steps: [OnboardingStep] = [
        OnboardingStep(
            id: "welcome",
            title: "Welcome",
            body: "Let's begin your journey to peaceful sleep",
            kind: .welcome
        ),
        OnboardingStep(
            id: "proof",
            kicker: "Made for slow, quiet nights",
            title: "The sleep sounds you shape yourself",
            body: "Every sound at its own level, faded out on your timer.",
            kind: .socialProof
        ),
        OnboardingStep(
            id: "before-after",
            title: "Unlock the power of a sleep routine",
            body: "The same sounds at the same time tell your body the day is over.",
            kind: .beforeAfter
        ),
        OnboardingStep(
            id: "satisfaction",
            title: "How satisfied are you with your sleep?",
            body: "",
            kind: .question(OnboardingQuestion(id: "satisfaction", options: [
                OnboardingOption(id: "very-satisfied", label: "Very satisfied", badge: "face-great"),
                OnboardingOption(id: "neutral", label: "Neutral", badge: "face-okay"),
                OnboardingOption(id: "unsatisfied", label: "Unsatisfied", badge: "face-poor"),
                OnboardingOption(id: "very-unsatisfied", label: "Very unsatisfied", badge: "face-bad"),
            ]))
        ),
        OnboardingStep(
            id: "reinforcement",
            title: "Don't worry!\nWe're here to help",
            body: "A steady bedtime sound makes falling asleep easier **night after night**. Most people feel the change within **one week**.",
            kind: .reinforcement
        ),
        OnboardingStep(
            id: "goals",
            title: "What can we help you with?",
            body: "We are here for you.",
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
            title: "How many hours of sleep are you currently getting?",
            body: "",
            kind: .question(OnboardingQuestion(id: "hours", options: [
                OnboardingOption(id: "under-5", label: "Less than 5 hours", gauge: 0.3),
                OnboardingOption(id: "5", label: "5 hours", gauge: 0.5),
                OnboardingOption(id: "6", label: "6 hours", gauge: 0.7),
                OnboardingOption(id: "7-plus", label: "More than 7 hours", gauge: 0.92),
            ]))
        ),
        OnboardingStep(
            id: "sex",
            title: "Sex and hormone levels can influence sleep patterns",
            body: "Which option best describes you?",
            kind: .question(OnboardingQuestion(id: "sex", options: [
                OnboardingOption(id: "female", label: "Female"),
                OnboardingOption(id: "male", label: "Male"),
                OnboardingOption(id: "unsaid", label: "Prefer not to say"),
            ]))
        ),
        OnboardingStep(
            id: "age",
            title: "As we age, our sleep needs and challenges change",
            body: "Please select your age group.",
            kind: .question(OnboardingQuestion(id: "age", options: [
                OnboardingOption(id: "18-24", label: "18 – 24"),
                OnboardingOption(id: "25-34", label: "25 – 34"),
                OnboardingOption(id: "35-44", label: "35 – 44"),
                OnboardingOption(id: "45-54", label: "45 – 54"),
                OnboardingOption(id: "55-plus", label: "55+"),
            ]))
        ),
        OnboardingStep(
            id: "schedule",
            title: "Your daily routine plays a big role in sleep quality",
            body: "Which best describes your typical sleep schedule?",
            kind: .question(OnboardingQuestion(id: "schedule", options: [
                OnboardingOption(id: "standard", label: "Standard – I try to sleep at the same time each night"),
                OnboardingOption(id: "shift", label: "Shift work – it changes with a rotating schedule"),
                OnboardingOption(id: "irregular", label: "Irregular – it varies day to day"),
            ]))
        ),
        OnboardingStep(
            id: "goal-ruler",
            title: "Set the amount of hours you'd like to spend sleeping.",
            body: "Most adults need **7 to 9 hours** a night, but the right amount is a little different for each of us.",
            kind: .goalRuler
        ),
        OnboardingStep(
            id: "fact",
            title: "Did you know?",
            body: "A sudden sound stands out against silence. Under a **steady bed of noise**, the same sound is far less likely to wake you.",
            kind: .fact
        ),
        OnboardingStep(
            id: "feature-sounds",
            kicker: "Best sleep sounds",
            title: "Drift off with your favorite sounds and fall asleep faster",
            body: "",
            kind: .feature(.sounds)
        ),
        OnboardingStep(
            id: "feature-mixes",
            kicker: "Mixes for tonight",
            title: "Start from a ready-made scene, or build your own",
            body: "",
            kind: .feature(.mixes)
        ),
        OnboardingStep(
            id: "feature-timer",
            kicker: "Gentle sleep timer",
            title: "It fades out once you're asleep",
            body: "",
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
