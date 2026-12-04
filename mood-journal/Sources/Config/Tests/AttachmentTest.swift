import Foundation

/// The attachment pattern you lean on most, by the option picked most.
enum AttachmentTest {
    static let definition = TestDefinition(
        id: "attachment",
        title: "Attachment Style",
        summary: "Understand how you bond, trust and pull away.",
        about: "Eight relationship moments, each with four ways you might react. Pick your most honest first reaction. Attachment styles are patterns, not labels, and they can shift over time.",
        kind: .test,
        cover: "cover-attachment",
        minutes: 3,
        tags: ["Relationships", "Trust"],
        benefits: ["See your patterns in love", "Understand your reactions", "Build more secure bonds"],
        style: .choice,
        questions: [
            .choose("Your partner hasn't replied for hours. You…", AttachmentTest.options(
                secure: "Assume they're busy and carry on",
                anxious: "Check your phone again and again",
                avoidant: "Feel relieved to have space",
                fearful: "Worry, then tell yourself you don't care")),
            .choose("Someone gets close quickly. You…", AttachmentTest.options(
                secure: "Enjoy it and let it grow naturally",
                anxious: "Hope it lasts and fear it won't",
                avoidant: "Start to feel a bit trapped",
                fearful: "Want it but pull back")),
            .choose("After a disagreement, you…", AttachmentTest.options(
                secure: "Talk it through when you're both calm",
                anxious: "Need to fix it right away",
                avoidant: "Go quiet and need time alone",
                fearful: "Swing between reaching out and shutting down")),
            .choose("When you need support, you…", AttachmentTest.options(
                secure: "Ask for it",
                anxious: "Hint and hope they notice",
                avoidant: "Handle it alone",
                fearful: "Want it but expect to be let down")),
            .choose("Thinking about depending on someone feels…", AttachmentTest.options(
                secure: "Natural and safe",
                anxious: "Necessary but scary",
                avoidant: "Uncomfortable",
                fearful: "Confusing")),
            .choose("When a partner says \"I love you\" you…", AttachmentTest.options(
                secure: "Feel warm and say it back if you mean it",
                anxious: "Feel relief, for now",
                avoidant: "Feel pressure",
                fearful: "Doubt it's really true")),
            .choose("A friend cancels plans. You think…", AttachmentTest.options(
                secure: "No problem, we'll reschedule",
                anxious: "Did I do something wrong?",
                avoidant: "Fine, more time for me",
                fearful: "People always let me down")),
            .choose("Your ideal relationship has…", AttachmentTest.options(
                secure: "Closeness and freedom in balance",
                anxious: "Lots of reassurance",
                avoidant: "Plenty of independence",
                fearful: "Safety I'm not sure exists")),
        ],
        scoring: .dominant,
        outcomes: [
            TestOutcome(id: "secure", headline: "I bond securely", detail: "You're comfortable with closeness and with space. You trust and communicate openly. Keep modelling that steadiness for the people around you."),
            TestOutcome(id: "anxious", headline: "I bond anxiously", detail: "You care deeply and fear losing connection. Naming your needs directly, and self-soothing before reacting, can help you feel safer."),
            TestOutcome(id: "avoidant", headline: "I value my independence", detail: "You protect your space and rely on yourself. Sharing a small need with someone you trust can feel freeing, not trapping."),
            TestOutcome(id: "fearful", headline: "I want closeness and fear it", detail: "You long for connection but expect hurt. That push and pull makes sense. Gentle, steady relationships, and support, can rebuild trust."),
        ]
    )

    private static func options(secure: String, anxious: String, avoidant: String, fearful: String) -> [TestOption] {
        [
            TestOption(text: secure, key: "secure"), TestOption(text: anxious, key: "anxious"),
            TestOption(text: avoidant, key: "avoidant"), TestOption(text: fearful, key: "fearful"),
        ]
    }
}
