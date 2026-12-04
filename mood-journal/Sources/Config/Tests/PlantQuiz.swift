import Foundation

/// Which plant matches how you grow.
enum PlantQuiz {
    private static let keys = ["sunflower", "fern", "cactus", "lavender"]

    static let definition = TestDefinition(
        id: "plant",
        title: "Which Plant Are You?",
        summary: "A playful look at how you grow and thrive.",
        about: "Six quick picks about what you need to flourish. Plants, like people, all grow differently.",
        kind: .quiz,
        cover: "cover-plant",
        minutes: 1,
        tags: ["Growth", "Fun"],
        benefits: ["Learn what helps you thrive", "A gentle smile"],
        style: .choice,
        questions: [
            .choose("You thrive with…", QuizOptions.four(keys, ["Lots of sunshine", "Gentle shade", "Very little fuss", "A calm routine"])),
            .choose("Pick a spot at a party.", QuizOptions.four(keys, ["Centre of the room", "A cosy corner", "Near the door", "Out in the garden"])),
            .choose("When life gets dry, you…", QuizOptions.four(keys, ["Turn toward the light", "Seek comfort", "Rely on your reserves", "Slow down and breathe"])),
            .choose("Friends describe you as…", QuizOptions.four(keys, ["Cheerful", "Gentle", "Resilient", "Soothing"])),
            .choose("Pick a gift.", QuizOptions.four(keys, ["Concert tickets", "A soft throw", "A sturdy backpack", "A candle"])),
            .choose("Your growth style is…", QuizOptions.four(keys, ["Fast and bold", "Slow and lush", "Tough and steady", "Quiet and fragrant"])),
        ],
        scoring: .dominant,
        outcomes: [
            TestOutcome(id: "sunflower", headline: "I'm a sunflower", detail: "Bright and optimistic, you turn toward the light and lift others up."),
            TestOutcome(id: "fern", headline: "I'm a fern", detail: "Gentle and lush, you grow best with care and a little shade."),
            TestOutcome(id: "cactus", headline: "I'm a cactus", detail: "Resilient and self-reliant, you thrive even when times are tough."),
            TestOutcome(id: "lavender", headline: "I'm lavender", detail: "Calm and soothing, you bring peace wherever you grow."),
        ]
    )
}
