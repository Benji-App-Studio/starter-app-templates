import Foundation

/// Everything on the Explore tab. Edit or add sections and articles here.
enum ExploreLibrary {
    static let sections: [ExploreSection] = [
        ExploreSection(
            id: "freedom", title: "Regaining your freedom",
            intro: "Why smoking feels automatic, and how to take the wheel back one routine at a time.",
            art: .exLighthouse,
            articles: [
                Article(id: "freedom-autopilot", title: "Smoking on autopilot", minutes: 3, art: .exLighthouse, paragraphs: [
                    "Most cigarettes aren't decisions. They're attached to something else: the first coffee, the walk to the car, the end of a meal. Your brain has learned the pairing so well that the urge arrives before you've even thought about it.",
                    "That's good news. A habit tied to a moment can be untied from it. Start by noticing. For the next few days, when you log a craving, pick the context. Patterns show up quickly.",
                    "Once you can see your three or four biggest moments, you can plan something else for each one. Not forever, just for today.",
                ]),
                Article(id: "freedom-reasons", title: "Your reasons are your compass", minutes: 2, art: .exCompass, paragraphs: [
                    "The reason you gave at the start is more than an answer to a question. On hard days, it's the thing that points you forward.",
                    "Write it in your own words on your profile, under My compass. Add the sentence you'd say to a friend in your place. Short is better: you'll read it in a hurry.",
                    "Some people change their reason after a few weeks. That's fine. What matters is that it still feels true when you read it.",
                ]),
                Article(id: "freedom-identity", title: "From quitting to being free", minutes: 3, art: .exPath, paragraphs: [
                    "There's a difference between \"I'm trying not to smoke\" and \"I don't smoke.\" The first keeps the cigarette at the centre. The second puts you there.",
                    "You don't have to believe it on day one. Try saying it out loud when someone offers you one. Each time, it gets a little more natural.",
                    "Your timer, your goals and your trophies are proof you can point to. Look at them when the old story comes back.",
                ]),
            ]
        ),
        ExploreSection(
            id: "cravings", title: "Getting through cravings",
            intro: "What a craving is, how long it lasts, and a toolbox for the moment it hits.",
            art: .exTarget,
            articles: [
                Article(id: "cravings-wave", title: "Ride the wave", minutes: 2, art: .exTarget, paragraphs: [
                    "A craving rises, peaks and falls, usually within a few minutes. It feels endless at the top, but it isn't.",
                    "Instead of fighting it, try watching it like a wave. Rate how strong it is, then rate it again two minutes later. Logging cravings in the app does exactly this.",
                    "Every wave you ride out teaches you that you can. The count on your dashboard is the record.",
                ]),
                Article(id: "cravings-toolbox", title: "Build your toolbox", minutes: 3, art: .exWhiteboard, paragraphs: [
                    "A good toolbox has something for your hands, something for your mouth and something for your head.",
                    "Hands: a pen, a stress ball, your phone's breathing exercise. Mouth: a glass of water, gum, a crunchy snack. Head: your compass sentence, a short walk, a message to someone.",
                    "Pick one from each and keep them close for the first weeks. The + button gets you to breathing in two taps.",
                ]),
                Article(id: "cravings-triggers", title: "Plan for your triggers", minutes: 3, art: .exTelescope, paragraphs: [
                    "Some moments are predictable: Friday drinks, a stressful meeting, a long drive. You can't avoid all of them, but you can plan.",
                    "For each one, decide in advance what you'll do instead and for how long. \"I'll hold a glass of sparkling water for the first hour\" is a plan. \"I'll try\" is not.",
                    "Afterwards, write a memory. It turns a hard evening into a win you can read later.",
                ]),
            ]
        ),
        ExploreSection(
            id: "routines", title: "Food and new routines",
            intro: "Meals, snacks, coffee and sleep: small changes that make the days easier.",
            art: .exFruit,
            articles: [
                Article(id: "routines-meals", title: "After the meal", minutes: 2, art: .exFruit, paragraphs: [
                    "The cigarette after a meal is one of the hardest to let go, because it marks the end of something.",
                    "Find a new full stop: brush your teeth, make a tea, get up and wash your plate, take a five-minute walk. Anything that tells you the meal is over.",
                    "Keep fruit or something crunchy nearby for the first weeks if you feel like snacking more.",
                ]),
                Article(id: "routines-coffee", title: "Coffee without a cigarette", minutes: 2, art: .exMug, paragraphs: [
                    "If coffee and a cigarette always went together, coffee alone can feel strange at first.",
                    "Change something small: a different mug, a different spot, tea for a week. Breaking the scene weakens the pairing.",
                    "It's temporary. After a while, coffee is just coffee again.",
                ]),
                Article(id: "routines-mornings", title: "New mornings", minutes: 3, art: .weatherSunny, paragraphs: [
                    "The first cigarette of the day is often the most automatic. Plan your first ten minutes instead.",
                    "Open a window, drink a glass of water, do your daily check-in. A two-minute breathing exercise is a calm way to start.",
                    "Mornings set the tone. A good one makes the rest of the day lighter.",
                ]),
            ]
        ),
        ExploreSection(
            id: "money", title: "Money and motivation",
            intro: "Turn the money you no longer spend into something you'll enjoy.",
            art: .trophyPiggy,
            articles: [
                Article(id: "money-see", title: "See your savings", minutes: 2, art: .trophyPiggy, paragraphs: [
                    "Money saved is the easiest progress to feel. Your dashboard counts it from the moment you quit.",
                    "Tap the Money card to see what a week, a month and a year add up to. Most people are surprised by the year.",
                    "If you use gum, patches or an e-cigarette, add them under I configure my substitutes so the figure stays honest.",
                ]),
                Article(id: "money-challenge", title: "Give it a purpose", minutes: 3, art: .exCompass, paragraphs: [
                    "Savings feel better with a goal. A budget challenge turns them into a trip, a gift or a new bike.",
                    "Pick something you'd really enjoy, set the amount, and watch the bar fill. Write down why it matters and the first small step.",
                    "When you reach it, treat yourself. You earned it.",
                ]),
                Article(id: "money-rewards", title: "Small rewards along the way", minutes: 2, art: .exBell, paragraphs: [
                    "Big goals are far away. Small rewards keep you going until you get there.",
                    "At each goal on your dashboard, spend a little of what you've saved on something nice: a book, a meal, a cinema ticket.",
                    "You're not just quitting something. You're building a life you like more.",
                ]),
            ]
        ),
    ]

    static var allArticles: [Article] { sections.flatMap(\.articles) }

    static func section(containing article: Article) -> ExploreSection? {
        sections.first { $0.articles.contains(article) }
    }
}
