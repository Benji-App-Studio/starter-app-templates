import Foundation

/// Which everyday strength stands out.
enum SuperpowerQuiz {
    private static let keys = ["empathy", "courage", "creativity", "calm"]

    static let definition = TestDefinition(
        id: "power",
        title: "Your Hidden Superpower",
        summary: "Discover the strength you bring every day.",
        about: "Six quick picks about how you show up. Everyone has a superpower: here's yours.",
        kind: .quiz,
        cover: "cover-power",
        minutes: 1,
        tags: ["Strengths", "Fun"],
        benefits: ["Name a strength to lean on", "A confidence boost"],
        style: .choice,
        questions: [
            .choose("A friend is upset. You…", QuizOptions.four(keys, ["Listen and understand", "Help them take action", "Cheer them up with an idea", "Stay steady beside them"])),
            .choose("Pick a hero trait.", QuizOptions.four(keys, ["Kindness", "Bravery", "Imagination", "Patience"])),
            .choose("A plan falls apart. You…", QuizOptions.four(keys, ["Check everyone's okay", "Jump in and fix it", "Invent a new plan", "Keep everyone calm"])),
            .choose("People often thank you for…", QuizOptions.four(keys, ["Understanding them", "Standing up for them", "Fresh ideas", "Being a calm presence"])),
            .choose("Pick a tool.", QuizOptions.four(keys, ["A warm blanket", "A shield", "A paintbrush", "An anchor"])),
            .choose("Your best moments are when you…", QuizOptions.four(keys, ["Connect deeply", "Overcome a fear", "Make something new", "Find peace"])),
        ],
        scoring: .dominant,
        outcomes: [
            TestOutcome(id: "empathy", headline: "My superpower is empathy", detail: "You feel what others feel and make them feel seen. Remember to turn that care inward too."),
            TestOutcome(id: "courage", headline: "My superpower is courage", detail: "You act even when it's scary. That bravery inspires the people around you."),
            TestOutcome(id: "creativity", headline: "My superpower is creativity", detail: "You see possibilities others miss. Give your ideas time and space to grow."),
            TestOutcome(id: "calm", headline: "My superpower is calm", detail: "You're steady when things get stormy. People feel safer around you."),
        ]
    )
}
