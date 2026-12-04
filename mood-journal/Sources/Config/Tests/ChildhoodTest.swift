import Foundation

/// How early experiences may still echo today, scored by total.
enum ChildhoodTest {
    static let definition = TestDefinition(
        id: "childhood",
        title: "Childhood Echoes",
        summary: "Notice which early patterns still shape your days.",
        about: "Ten statements about how you treat yourself and others now. Many habits we carry started as smart ways to cope as a child. Seeing them clearly is the first step to choosing new ones.",
        kind: .test,
        cover: "cover-childhood",
        minutes: 3,
        tags: ["Inner child", "Healing"],
        benefits: ["Spot patterns you learned early", "Be kinder to your younger self", "Choose what to keep"],
        style: .likert,
        questions: [
            .agree("I find it hard to ask for help, even when I need it."),
            .agree("I feel responsible for other people's moods."),
            .agree("Mistakes make me feel like I'm not good enough."),
            .agree("I hide my feelings so I don't burden anyone."),
            .agree("Praise makes me uncomfortable."),
            .agree("I keep the peace even when something feels wrong."),
            .agree("Resting feels like I'm being lazy."),
            .agree("I expect people to leave or let me down."),
            .agree("I feel safe showing people who I really am.", reversed: true),
            .agree("I can say no without feeling guilty.", reversed: true),
        ],
        scoring: .bands([
            TestBand(upTo: 0.35, outcomeID: "rooted"),
            TestBand(upTo: 0.65, outcomeID: "healing"),
            TestBand(upTo: 1, outcomeID: "carrying"),
        ]),
        outcomes: [
            TestOutcome(id: "rooted", headline: "I feel rooted", detail: "Old patterns have a light hold on you. You can ask for what you need and rest without guilt. Keep tending the habits that feel safe."),
            TestOutcome(id: "healing", headline: "I'm healing as I grow", detail: "Some early patterns still show up, especially under stress. Noticing them is already change. Try one small act of kindness to your younger self each day."),
            TestOutcome(id: "carrying", headline: "I'm carrying a lot", detail: "Many of your reactions started as ways to stay safe. They made sense then. Gentle journaling, and talking to someone you trust, can help you set some of it down."),
        ]
    )
}
