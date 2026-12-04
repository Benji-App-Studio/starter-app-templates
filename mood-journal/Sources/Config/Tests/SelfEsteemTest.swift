import Foundation

/// How you value yourself, by total.
enum SelfEsteemTest {
    static let definition = TestDefinition(
        id: "esteem",
        title: "Self-Esteem",
        summary: "See how you value yourself day to day.",
        about: "Ten statements about how you see your worth. Answer as you feel most days. Self-esteem isn't fixed: it grows with small acts of self-respect.",
        kind: .test,
        cover: "cover-esteem",
        minutes: 2,
        tags: ["Confidence", "Self-love"],
        benefits: ["Understand your self-talk", "See where confidence dips", "Build steady self-worth"],
        style: .likert,
        questions: [
            .agree("I feel I have a number of good qualities.", reversed: true),
            .agree("I can accept compliments without brushing them off.", reversed: true),
            .agree("I feel I'm as worthy as the people around me.", reversed: true),
            .agree("I take on challenges even if I might fail.", reversed: true),
            .agree("I can stand up for what I need.", reversed: true),
            .agree("I often feel like a fraud."),
            .agree("I put myself down before anyone else can."),
            .agree("I need others' approval to feel okay."),
            .agree("I dwell on my mistakes for days."),
            .agree("I feel I don't deserve good things."),
        ],
        scoring: .bands([
            TestBand(upTo: 0.35, outcomeID: "steady"),
            TestBand(upTo: 0.65, outcomeID: "growing"),
            TestBand(upTo: 1, outcomeID: "fragile"),
        ]),
        outcomes: [
            TestOutcome(id: "steady", headline: "I know my worth", detail: "You hold a steady, kind view of yourself. Keep showing up for yourself the way you would for a good friend."),
            TestOutcome(id: "growing", headline: "My confidence is growing", detail: "You value yourself, but doubt creeps in. Each evening, write one thing you handled well. Evidence beats the inner critic."),
            TestOutcome(id: "fragile", headline: "I'm learning to value myself", detail: "You've been hard on yourself. Worth isn't earned by being perfect. Start small: keep one promise to yourself today and notice it."),
        ]
    )
}
