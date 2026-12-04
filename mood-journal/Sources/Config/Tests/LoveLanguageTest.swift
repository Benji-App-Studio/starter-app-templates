import Foundation

/// Which way of giving and receiving love comes most naturally, by the option picked most.
enum LoveLanguageTest {
    static let definition = TestDefinition(
        id: "love",
        title: "Love Language",
        summary: "Learn how you most like to give and feel love.",
        about: "Eight everyday moments, each with five ways it could go. Pick the one that would mean the most to you. Your result shows the kind of care that fills you up, which is useful to share with the people close to you.",
        kind: .test,
        cover: "cover-love",
        minutes: 3,
        tags: ["Relationships", "Love"],
        benefits: ["Name what makes you feel loved", "Ask for it more clearly", "Understand the people you love"],
        style: .choice,
        questions: [
            .choose("After a hard day, what helps most?", LoveLanguageTest.options(
                words: "Hearing \"I'm proud of you\"", time: "An evening together, phones away",
                gifts: "A small treat they picked for me", acts: "They handle dinner so I can rest",
                touch: "A long hug")),
            .choose("Which birthday would you love most?", LoveLanguageTest.options(
                words: "A heartfelt letter", time: "A whole day planned around us",
                gifts: "A thoughtful present", acts: "Chores done before I wake up",
                touch: "Cosy closeness all day")),
            .choose("What makes you feel noticed?", LoveLanguageTest.options(
                words: "A specific compliment", time: "Undivided attention when I talk",
                gifts: "Something that reminded them of me", acts: "Help without me asking",
                touch: "A hand on my shoulder")),
            .choose("What hurts most when it's missing?", LoveLanguageTest.options(
                words: "Kind words", time: "Time together",
                gifts: "Little surprises", acts: "Help with the load",
                touch: "Affection")),
            .choose("How do you usually show you care?", LoveLanguageTest.options(
                words: "I tell people what I appreciate", time: "I make time for them",
                gifts: "I pick out little things", acts: "I do things for them",
                touch: "I hug and hold hands")),
            .choose("Pick a perfect weekend moment.", LoveLanguageTest.options(
                words: "A deep, honest talk", time: "A long walk together",
                gifts: "Finding a keepsake at a market", acts: "Tackling a project side by side",
                touch: "Curling up on the sofa")),
            .choose("When you're stressed, you wish someone would…", LoveLanguageTest.options(
                words: "Remind me I can do this", time: "Just sit with me",
                gifts: "Bring me my favourite snack", acts: "Take one task off my plate",
                touch: "Hold me")),
            .choose("Which message would make your day?", LoveLanguageTest.options(
                words: "\"You mean so much to me\"", time: "\"Free tonight? Let's hang out\"",
                gifts: "\"Saw this and thought of you\"", acts: "\"I picked up what you needed\"",
                touch: "\"Can't wait to hug you\"")),
        ],
        scoring: .dominant,
        outcomes: [
            TestOutcome(id: "words", headline: "I feel loved through words", detail: "Kind, specific words stay with you. Let people know a simple \"thank you\" or \"I'm proud of you\" goes a long way."),
            TestOutcome(id: "time", headline: "I feel loved through time", detail: "Full attention is your favourite gift. Protect phone-free time with the people who matter."),
            TestOutcome(id: "gifts", headline: "I feel loved through gifts", detail: "It's the thought that counts for you: being remembered. Small tokens carry big meaning."),
            TestOutcome(id: "acts", headline: "I feel loved through help", detail: "Actions speak loudest to you. Feeling supported with the load is how you know you're cared for."),
            TestOutcome(id: "touch", headline: "I feel loved through touch", detail: "Closeness grounds you. Hugs and warmth help you feel safe and connected."),
        ]
    )

    private static func options(words: String, time: String, gifts: String, acts: String, touch: String) -> [TestOption] {
        [
            TestOption(text: words, key: "words"), TestOption(text: time, key: "time"),
            TestOption(text: gifts, key: "gifts"), TestOption(text: acts, key: "acts"),
            TestOption(text: touch, key: "touch"),
        ]
    }
}
