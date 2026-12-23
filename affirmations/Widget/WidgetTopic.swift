import AppIntents

/// The topics a widget can show: the free ones, so the widget needs no account or app group.
enum WidgetTopic: String, AppEnum {
    case general
    case selfLove = "self-love"
    case positiveThinking = "positive-thinking"
    case stressAnxiety = "stress-anxiety"
    case gratitude
    case happiness
    case growth
    case body
    case love

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Topic"

    static let caseDisplayRepresentations: [WidgetTopic: DisplayRepresentation] = [
        .general: "General",
        .selfLove: "Loving myself",
        .positiveThinking: "Positive thinking",
        .stressAnxiety: "Stress & anxiety",
        .gratitude: "Being thankful",
        .happiness: "Happiness",
        .growth: "Personal growth",
        .body: "Loving my body",
        .love: "Love",
    ]

    /// Lines that read the same for everyone: no name, no gendered wording.
    var lines: [Affirmation] {
        let topics = self == .general ? LibraryCategory.topics.map(\.id) : [rawValue]
        return topics.flatMap(AffirmationLibrary.lines(in:)).filter { !$0.needsName && $0.audience == nil }
    }
}
