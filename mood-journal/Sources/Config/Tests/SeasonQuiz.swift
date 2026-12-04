import Foundation

/// Which season matches your mood.
enum SeasonQuiz {
    private static let keys = ["spring", "summer", "autumn", "winter"]

    static let definition = TestDefinition(
        id: "season",
        title: "Which Season Are You?",
        summary: "A light quiz about your energy and mood.",
        about: "Six quick picks about what you love. Just for fun, and a gentle way to notice what lifts you.",
        kind: .quiz,
        cover: "cover-season",
        minutes: 1,
        tags: ["Fun", "Mood"],
        benefits: ["A two-minute mood lift", "Notice what energises you"],
        style: .choice,
        questions: [
            .choose("Pick a morning.", QuizOptions.four(keys, ["Birdsong and an open window", "Sunshine and a swim", "Fog, a scarf and coffee", "Snow outside, blankets inside"])),
            .choose("Pick a colour.", QuizOptions.four(keys, ["Fresh green", "Bright yellow", "Rust orange", "Soft white"])),
            .choose("Pick a weekend.", QuizOptions.four(keys, ["Planting something new", "A festival with friends", "A long book and a walk", "A quiet cabin"])),
            .choose("What do you bring to a group?", QuizOptions.four(keys, ["New ideas", "Energy", "Warmth", "Calm"])),
            .choose("Pick a drink.", QuizOptions.four(keys, ["Mint tea", "Lemonade", "Spiced cider", "Hot chocolate"])),
            .choose("Your ideal pace is…", QuizOptions.four(keys, ["Growing steadily", "Full speed", "Slow and cosy", "Still and restful"])),
        ],
        scoring: .dominant,
        outcomes: [
            TestOutcome(id: "spring", headline: "I'm spring", detail: "Fresh starts and growth light you up. You bring hope to the people around you."),
            TestOutcome(id: "summer", headline: "I'm summer", detail: "You're bright, social and full of life. Your energy is contagious."),
            TestOutcome(id: "autumn", headline: "I'm autumn", detail: "Cosy, thoughtful and warm. You find beauty in slowing down."),
            TestOutcome(id: "winter", headline: "I'm winter", detail: "Calm and deep. You recharge in stillness and bring peace to others."),
        ]
    )
}
