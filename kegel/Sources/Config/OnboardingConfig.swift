import Foundation

/// Every word and answer of the onboarding quiz. Answers are stored by question id in `AppModel`.
enum OnboardingConfig {
    static let goal = OnboardingQuestion(
        id: "goal", title: "What do you want to train for?",
        subtitle: "Pick as many as you like.",
        options: [
            OnboardingOption(id: "intense", label: "More intense orgasms", symbol: "bolt.fill"),
            OnboardingOption(id: "last", label: "Last longer during sex", symbol: "timer"),
            OnboardingOption(id: "firm", label: "Firmer erections", symbol: "chart.line.uptrend.xyaxis"),
        ],
        allowsMultiple: true
    )

    static let age = OnboardingQuestion(
        id: "age", title: "Select your age range",
        subtitle: "Pelvic floor muscles change with age. Your plan starts where you are.",
        options: [
            OnboardingOption(id: "18-30", label: "18–30", art: "artAgeYoung"),
            OnboardingOption(id: "31-55", label: "31–55", art: "artAgeMid"),
            OnboardingOption(id: "55+", label: "55+", art: "artAgeSenior"),
        ]
    )

    static let body = OnboardingQuestion(
        id: "body", title: "Choose your body type",
        options: [
            OnboardingOption(id: "slim", label: "Slim", art: "artBodySlim"),
            OnboardingOption(id: "average", label: "Average", art: "artBodyAverage"),
            OnboardingOption(id: "athletic", label: "Athletic", art: "artBodyAthletic"),
            OnboardingOption(id: "heavier", label: "Heavier", art: "artBodyHeavy"),
        ]
    )

    static let heard = OnboardingQuestion(
        id: "heard", title: "Have you ever heard of Kegel exercises?",
        options: [
            OnboardingOption(id: "no", label: "No", symbol: "xmark"),
            OnboardingOption(id: "yes", label: "Yes", symbol: "checkmark"),
        ],
        note: "Kegels are simple squeeze-and-release exercises for the pelvic floor, the muscles that support your bladder and play a part in erections and ejaculation."
    )

    static let erection = OnboardingQuestion(
        id: "erection", title: "Do you ever have trouble getting or keeping an erection?",
        options: frequency(["Never", "Sometimes", "Often", "Always"])
    )

    static let finish = OnboardingQuestion(
        id: "finish", title: "How often do you finish sooner than you'd like?",
        options: frequency(["Rarely", "Sometimes", "Often", "Almost always"])
    )

    static let sleep = OnboardingQuestion(
        id: "sleep", title: "How would you rate your sleep?",
        options: frequency(["Poor", "Average", "Good", "Great"])
    )

    static let habits = OnboardingQuestion(
        id: "habits", title: "Any of these habits?",
        subtitle: "Pick all that apply.",
        options: [
            OnboardingOption(id: "none", label: "None of them", symbol: "hand.thumbsup", isExclusive: true),
            OnboardingOption(id: "smoking", label: "Smoking", symbol: "smoke"),
            OnboardingOption(id: "alcohol", label: "Too much alcohol", symbol: "wineglass"),
            OnboardingOption(id: "sugar", label: "Too much sugar", symbol: "birthday.cake"),
            OnboardingOption(id: "junk", label: "Junk food", symbol: "takeoutbag.and.cup.and.straw"),
            OnboardingOption(id: "screens", label: "Lots of screen time", symbol: "iphone"),
        ],
        allowsMultiple: true
    )

    static let stress = OnboardingQuestion(
        id: "stress", title: "How stressed do you usually feel?",
        options: frequency(["Low", "Medium", "High"])
    )

    static let bladder = OnboardingQuestion(
        id: "bladder", title: "Do any of these apply to you?",
        subtitle: "Pick all that apply.",
        options: [
            OnboardingOption(id: "frequent", label: "I need to urinate often", symbol: "drop"),
            OnboardingOption(id: "leaks", label: "Occasional leaks or dribbles", symbol: "drop.halffull"),
            OnboardingOption(id: "constipation", label: "Constipation", symbol: "hourglass"),
            OnboardingOption(id: "digestion", label: "Digestion trouble", symbol: "fork.knife"),
            OnboardingOption(id: "none", label: "None of these", symbol: "hand.thumbsup", isExclusive: true),
        ],
        allowsMultiple: true,
        note: "A strong pelvic floor supports your bladder and bowel. If any of these are new or bothering you, mention them to a doctor too."
    )

    /// The value page after the body type: what the plan is and why it works.
    static let proofTitle = "Built for men who'd rather train than guess"
    static let proofBody = "Pelvic floor exercises are widely recommended for men's bladder control and sexual health. Holdfast turns them into a plan you can follow in a few minutes a day."
    static let proofPoints = [
        ("timer", "Up to 3 short sessions a day, a minute or two each"),
        ("chart.line.uptrend.xyaxis", "Holds get longer as you level up"),
        ("lock", "Private: everything stays on this phone"),
    ]

    /// The four short lessons before the plan is built.
    static let lessons: [LessonPage] = [
        LessonPage(art: "artArm", title: "Your pelvic floor is a muscle",
                   body: "Like your arms, it gets stronger with regular, specific training. Squeeze, hold, release, repeat."),
        LessonPage(art: "artPelvis", title: "Simple, studied, sensible",
                   body: "Pelvic floor training has been studied for decades. No gadgets and no hype, just a well-known exercise done properly."),
        LessonPage(art: "artPills", title: "Training, not shortcuts",
                   body: "Holdfast is about building strength you keep. It is not a medicine and doesn't replace one: see a doctor for symptoms."),
        LessonPage(art: "artPhone", title: "We'll show you how",
                   body: "A pulsing guide tells you when to squeeze and when to let go, with a gentle tap on every change."),
    ]

    /// Lines the plan loader ticks off.
    static let buildingLines = ["Analysing your answers", "Choosing your exercises", "Setting your hold times", "Planning your first week"]

    private static func frequency(_ labels: [String]) -> [OnboardingOption] {
        labels.map { OnboardingOption(id: $0.lowercased(), label: $0) }
    }
}
