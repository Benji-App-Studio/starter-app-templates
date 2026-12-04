import Foundation

/// How scattered attention feels day to day, by total.
enum FocusTest {
    static let definition = TestDefinition(
        id: "focus",
        title: "Focus & Attention",
        summary: "See how easily your mind wanders, and why.",
        about: "Ten statements about attention, restlessness and getting started. This is a reflection on your habits, not a medical screening. If focus is getting in the way of daily life, a professional can help.",
        kind: .test,
        cover: "cover-focus",
        minutes: 3,
        tags: ["Focus", "Productivity"],
        benefits: ["Understand your attention style", "Find what helps you start", "Work with your brain, not against it"],
        style: .likert,
        questions: [
            .agree("I lose track of what I was doing when I'm interrupted."),
            .agree("Starting boring tasks feels almost impossible."),
            .agree("I misplace keys, phone or wallet often."),
            .agree("My mind drifts during conversations."),
            .agree("I feel restless when I have to sit still."),
            .agree("I jump between tasks without finishing them."),
            .agree("I underestimate how long things will take."),
            .agree("I can get so absorbed that I lose track of time."),
            .agree("I can usually focus when I decide to.", reversed: true),
            .agree("I finish what I start.", reversed: true),
        ],
        scoring: .bands([
            TestBand(upTo: 0.35, outcomeID: "steady"),
            TestBand(upTo: 0.65, outcomeID: "wandering"),
            TestBand(upTo: 1, outcomeID: "scattered"),
        ]),
        outcomes: [
            TestOutcome(id: "steady", headline: "My focus is steady", detail: "You can usually direct your attention where you want it. Keep protecting the conditions that help: rest, breaks and a clear next step."),
            TestOutcome(id: "wandering", headline: "My mind likes to wander", detail: "Your attention drifts, especially when tasks are dull. Short timers, a written next step and fewer open tabs can make starting easier."),
            TestOutcome(id: "scattered", headline: "My attention feels scattered", detail: "Focus takes real effort for you right now. Be gentle with yourself. Break tasks into tiny steps, and consider talking to a professional if it's affecting daily life."),
        ]
    )
}
