import Foundation

/// Which place helps you feel calm.
enum CalmPlaceQuiz {
    private static let keys = ["forest", "beach", "mountain", "garden"]

    static let definition = TestDefinition(
        id: "calmplace",
        title: "Your Calm Place",
        summary: "Find the place your mind goes to rest.",
        about: "Six quick picks about sounds, textures and moments. Your result is a place to picture whenever you need a breather.",
        kind: .quiz,
        cover: "cover-calmplace",
        minutes: 1,
        tags: ["Calm", "Fun"],
        benefits: ["A picture to return to when stressed", "A quick calming break"],
        style: .choice,
        questions: [
            .choose("Pick a sound.", QuizOptions.four(keys, ["Rustling leaves", "Waves", "Wind on a ridge", "Bees and birds"])),
            .choose("Pick a texture.", QuizOptions.four(keys, ["Soft moss", "Warm sand", "Cool stone", "Fresh petals"])),
            .choose("Pick a light.", QuizOptions.four(keys, ["Dappled shade", "Golden sunset", "Clear blue sky", "Soft morning sun"])),
            .choose("Pick a way to unwind.", QuizOptions.four(keys, ["A slow walk", "Floating in water", "A big view", "Tending plants"])),
            .choose("Pick a smell.", QuizOptions.four(keys, ["Pine", "Sea salt", "Crisp air", "Roses"])),
            .choose("Who's there with you?", QuizOptions.four(keys, ["Just me", "Someone I love", "A few good friends", "My family"])),
        ],
        scoring: .dominant,
        outcomes: [
            TestOutcome(id: "forest", headline: "My calm place is a forest", detail: "Quiet, sheltered and green. Picture tall trees and soft light when you need to slow down."),
            TestOutcome(id: "beach", headline: "My calm place is the beach", detail: "Waves in, waves out. Breathe with the tide when things feel too much."),
            TestOutcome(id: "mountain", headline: "My calm place is a mountain", detail: "Wide views put things in perspective. Imagine the clear air when your mind is crowded."),
            TestOutcome(id: "garden", headline: "My calm place is a garden", detail: "Growth and gentle care. Picture tending something small when you need grounding."),
        ]
    )
}
