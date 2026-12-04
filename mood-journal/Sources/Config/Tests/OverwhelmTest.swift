import Foundation

/// How much pressure feels like right now, by total.
enum OverwhelmTest {
    static let definition = TestDefinition(
        id: "overwhelm",
        title: "Am I Overwhelmed?",
        summary: "Check in with how much you're carrying lately.",
        about: "Ten statements about the last two weeks. This is a check-in to help you notice stress early, not a diagnosis. If you feel unsafe or can't cope, reach out to someone you trust or a local helpline.",
        kind: .test,
        cover: "cover-overwhelm",
        minutes: 2,
        tags: ["Stress", "Burnout"],
        benefits: ["Notice stress before it builds", "Name what's weighing on you", "Find one thing to let go"],
        style: .likert,
        questions: [
            .agree("I've felt like there's too much to do and not enough time."),
            .agree("Small problems have felt huge."),
            .agree("I've had trouble switching off at night."),
            .agree("I've snapped at people more than usual."),
            .agree("I've felt tired even after resting."),
            .agree("I've been putting off things I care about."),
            .agree("I've felt like I'm letting people down."),
            .agree("My body has felt tense or achy."),
            .agree("I've had time for things I enjoy.", reversed: true),
            .agree("I've felt able to handle what came up.", reversed: true),
        ],
        scoring: .bands([
            TestBand(upTo: 0.35, outcomeID: "balanced"),
            TestBand(upTo: 0.65, outcomeID: "stretched"),
            TestBand(upTo: 1, outcomeID: "overloaded"),
        ]),
        outcomes: [
            TestOutcome(id: "balanced", headline: "I'm feeling balanced", detail: "Life has its demands, but you're keeping up. Keep the habits that refill you, even on busy weeks."),
            TestOutcome(id: "stretched", headline: "I'm stretched thin", detail: "Pressure is building. Pick one thing you can drop, delegate or delay this week, and add one small moment of rest to your routine."),
            TestOutcome(id: "overloaded", headline: "I'm carrying too much", detail: "You've been under a lot of strain. You don't have to fix it all at once. Talk to someone you trust, and give yourself permission to rest today."),
        ]
    )
}
