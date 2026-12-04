import Foundation

/// Four tugs of war (energy, information, decisions, structure) give one of sixteen types.
enum PersonalityTest {
    static let definition = TestDefinition(
        id: "personality",
        title: "Personality Type",
        summary: "Find out how you recharge, decide and plan.",
        about: "Sixteen statements about how you spend energy, take in the world, make choices and organise your days. There are no right answers: pick what is true most of the time, not what you wish were true.",
        kind: .test,
        cover: "cover-personality",
        minutes: 4,
        tags: ["Self-knowledge", "Relationships"],
        benefits: ["See your natural strengths", "Understand how you recharge", "Know what drains you"],
        style: .likert,
        questions: [
            .agree("After a busy social day I feel energised rather than tired.", key: "E"),
            .agree("I think out loud and figure things out by talking.", key: "E"),
            .agree("I'd rather have a quiet night in than go to a party.", key: "I"),
            .agree("I need time alone to process before I share how I feel.", key: "I"),
            .agree("I trust facts and experience more than hunches.", key: "S"),
            .agree("I notice small practical details others miss.", key: "S"),
            .agree("I often get lost in ideas about what could be.", key: "N"),
            .agree("I enjoy patterns, symbols and hidden meanings.", key: "N"),
            .agree("When deciding, logic matters more to me than feelings.", key: "T"),
            .agree("I'd rather be honest than tactful.", key: "T"),
            .agree("I weigh how a choice will affect people first.", key: "F"),
            .agree("Harmony in a group matters a lot to me.", key: "F"),
            .agree("I like plans settled well ahead of time.", key: "J"),
            .agree("An unfinished task nags at me until it's done.", key: "J"),
            .agree("I keep my options open as long as I can.", key: "P"),
            .agree("I work best in a burst close to a deadline.", key: "P"),
        ],
        scoring: .axes([("E", "I"), ("S", "N"), ("T", "F"), ("J", "P")]),
        outcomes: PersonalityOutcomes.all
    )
}
