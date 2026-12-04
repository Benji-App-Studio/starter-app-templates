import Foundation

/// How kindly you relate to your body, by total.
enum BodyImageTest {
    static let definition = TestDefinition(
        id: "body",
        title: "Body Image",
        summary: "Reflect on how you see and treat your body.",
        about: "Ten statements about how you think and feel about your body. There are no right answers. Your result is a starting point for a kinder relationship with yourself.",
        kind: .test,
        cover: "cover-body",
        minutes: 2,
        tags: ["Self-love", "Body"],
        benefits: ["Notice your inner voice", "Shift toward body kindness", "Appreciate what your body does"],
        style: .likert,
        questions: [
            .agree("I appreciate what my body lets me do.", reversed: true),
            .agree("I can look in the mirror without criticising myself.", reversed: true),
            .agree("I wear what I like rather than what hides me.", reversed: true),
            .agree("I treat my body with care, not punishment.", reversed: true),
            .agree("I compare my body to others on social media."),
            .agree("I avoid photos of myself."),
            .agree("My mood depends on how I think I look."),
            .agree("I skip activities because of how my body looks."),
            .agree("I talk about my body in ways I'd never talk about a friend's."),
            .agree("I think about changing my body most days."),
        ],
        scoring: .bands([
            TestBand(upTo: 0.35, outcomeID: "kind"),
            TestBand(upTo: 0.65, outcomeID: "mixed"),
            TestBand(upTo: 1, outcomeID: "critical"),
        ]),
        outcomes: [
            TestOutcome(id: "kind", headline: "I'm at peace with my body", detail: "You treat your body mostly as a friend. Keep noticing what it does for you, especially on harder days."),
            TestOutcome(id: "mixed", headline: "I'm learning body kindness", detail: "Some days are kind, some are critical. Try swapping one harsh thought a day for a neutral one: \"My legs carried me today.\""),
            TestOutcome(id: "critical", headline: "My inner critic is loud", detail: "You've been hard on your body. That voice learned its words somewhere, and they aren't the truth. Curating your feed and journaling gratitude for your body can help."),
        ]
    )
}
