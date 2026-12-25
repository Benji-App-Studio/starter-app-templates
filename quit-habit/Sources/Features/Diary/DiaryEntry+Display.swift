import SwiftUI

/// What each kind of entry shows on its card and on its detail page.
extension DiaryEntry {
    var kind: DiaryKind {
        switch source {
        case .checkIn: .checkIn
        case .craving: .craving
        case .slip: .slip
        case .memory: .memory
        case .challenge, .trophy, .firstDay: .milestone
        case .breath: .breathing
        case .post: .circle
        }
    }

    /// The small coloured line at the top of the card, and the detail page's title.
    var label: String {
        switch source {
        case .checkIn: "Daily check-in"
        case .craving: "Craving"
        case .slip: "Slip"
        case .memory: "Memory"
        case .challenge: "New challenge"
        case .trophy: "Trophy"
        case .breath: "Breathing"
        case .post: "Shared in Circle"
        case .firstDay: "First day"
        }
    }

    var title: String {
        switch source {
        case .checkIn(let item): item.emotionValue?.title ?? "Indifferent"
        case .craving(let item): item.overcome ? "Craving overcome" : "Craving logged"
        case .slip(let item): item.count == 1 ? "Smoked 1 cigarette" : "Smoked \(item.count) cigarettes"
        case .memory(let item): item.moodValue.map { "Feeling \($0.title.lowercased())" } ?? "A note to myself"
        case .challenge(let item): item.name
        case .trophy(let trophy): trophy.title
        case .breath(let item): "\(item.exerciseValue?.title ?? "Guided") breathing"
        case .post(let item): item.title
        case .firstDay: "Your first day on \(AppConfig.name)"
        }
    }

    var subtitle: String? {
        switch source {
        case .checkIn(let item): item.details.joined(separator: ", ").nilIfEmpty
        case .craving(let item): item.moodValue.map { "Feeling \($0.title.lowercased())" }
        case .slip(let item): item.restarted ? "Counter restarted" : nil
        case .memory: nil
        case .challenge(let item): Self.goal(of: item, currencyCode: currencyCode)
        case .trophy(let trophy): "Won by \(trophy.reason)"
        case .breath(let item): Self.length(seconds: item.seconds)
        case .post(let item): item.categoryValue.title
        case .firstDay: "The start of your journey."
        }
    }

    /// A face or a trophy. Entries without one show `symbol` in a tinted circle.
    var art: Art? {
        switch source {
        case .checkIn(let item): item.emotionValue?.art
        case .craving(let item): item.moodValue?.art
        case .memory(let item): item.moodValue?.art
        case .trophy(let trophy): trophy.art
        case .firstDay: .trophySprout
        case .slip, .challenge, .breath, .post: nil
        }
    }

    var symbol: String {
        switch source {
        case .checkIn: "circle.dashed"
        case .challenge(let item): item.symbol
        case .breath(let item): item.exerciseValue?.symbol ?? kind.symbol
        case .craving, .slip, .memory, .trophy, .post, .firstDay: kind.symbol
        }
    }

    /// The words the person typed.
    var note: String? {
        switch source {
        case .checkIn(let item): item.because.nilIfEmpty
        case .slip(let item): item.note.nilIfEmpty
        case .memory(let item): item.text.nilIfEmpty
        case .post(let item): item.body.nilIfEmpty
        case .craving, .challenge, .trophy, .breath, .firstDay: nil
        }
    }

    var noteLabel: String {
        switch source {
        case .checkIn: "Because"
        case .memory: "I wrote"
        case .post: "My post"
        default: "Note"
        }
    }

    var tags: [DiaryTag] {
        switch source {
        case .checkIn(let item):
            item.confidenceValue.map { [DiaryTag(text: $0.title, art: $0.art)] } ?? []
        case .craving(let item):
            [item.contextValue.map { DiaryTag(text: $0.title, symbol: $0.symbol) },
             item.strategyValue.map { DiaryTag(text: $0.title, symbol: $0.symbol) }].compactMap { $0 }
        default:
            []
        }
    }

    /// Craving strength when it came and after the person acted, each 1 to 5.
    var strength: (before: Int, after: Int?)? {
        guard case .craving(let item) = source else { return nil }
        return (item.strength, item.strengthAfter)
    }

    /// Every entry opens its page but the first day, which has nothing more to show.
    var opensDetail: Bool {
        if case .firstDay = source { false } else { true }
    }

    /// Trophies and the first day take one line on the timeline.
    var isCompact: Bool {
        switch source {
        case .trophy, .firstDay: true
        default: false
        }
    }

    // MARK: Detail page

    var fields: [DiaryField] {
        switch source {
        case .checkIn(let item):
            [DiaryField(label: "Main feeling", value: item.emotionValue?.title ?? "Indifferent"),
             item.details.isEmpty ? nil : DiaryField(label: "More exactly", value: item.details.joined(separator: ", ")),
             DiaryField(label: "Confidence", value: item.confidenceValue?.title ?? "Not answered")].compactMap { $0 }
        case .craving(let item):
            [DiaryField(label: "Strength", value: Strength.title(item.strength)),
             item.strengthAfter.map { DiaryField(label: "Afterwards", value: Strength.title($0)) },
             item.moodValue.map { DiaryField(label: "Feeling", value: $0.title) },
             item.contextValue.map { DiaryField(label: "When", value: $0.title) },
             item.strategyValue.map { DiaryField(label: "What I did", value: $0.title) }].compactMap { $0 }
        case .slip(let item):
            [DiaryField(label: "Cigarettes", value: "\(item.count)"),
             DiaryField(label: "Counter", value: item.restarted ? "Restarted" : "Kept running")]
        case .memory(let item):
            item.moodValue.map { [DiaryField(label: "Feeling", value: $0.title)] } ?? []
        case .challenge(let item):
            [DiaryField(label: "Goal", value: Self.goal(of: item, currencyCode: currencyCode)),
             Self.scale(ChallengeScale.effort, at: item.effort).map { DiaryField(label: "Effort", value: $0) },
             Self.scale(ChallengeScale.confidence, at: item.confidence).map { DiaryField(label: "Confidence", value: $0) }].compactMap { $0 }
        case .breath(let item):
            [DiaryField(label: "Exercise", value: item.exerciseValue?.title ?? "Guided"),
             DiaryField(label: "Time", value: Self.length(seconds: item.seconds))]
        case .post(let item):
            [DiaryField(label: "Topic", value: item.categoryValue.title)]
        case .trophy, .firstDay:
            []
        }
    }

    /// Longer text on the detail page, each under its own heading.
    var notes: [DiaryField] {
        switch source {
        case .challenge(let item):
            [item.why.nilIfEmpty.map { DiaryField(label: "Why it matters", value: $0) },
             item.firstStep.nilIfEmpty.map { DiaryField(label: "First step", value: $0) }].compactMap { $0 }
        default:
            note.map { [DiaryField(label: noteLabel, value: $0)] } ?? []
        }
    }

    /// A line from the app under the facts: what the strategy does, or how the trophy was won.
    var aside: String? {
        switch source {
        case .craving(let item): item.strategyValue?.feedback
        case .slip: CravingStrategy.smoke.feedback
        case .breath(let item): item.exerciseValue?.benefits
        case .trophy(let trophy): "You won this trophy by \(trophy.reason)"
        case .checkIn, .memory, .challenge, .post, .firstDay: nil
        }
    }

    // MARK: Wording

    private static func goal(of challenge: Challenge, currencyCode: String) -> String {
        switch challenge.kindValue {
        case .budget:
            "Save \(Currency.format(challenge.budget ?? 0, code: currencyCode))"
        case .date:
            "Reach \((challenge.targetDate ?? challenge.createdAt).formatted(date: .abbreviated, time: .omitted))"
        }
    }

    /// "45 seconds", "1 minute", "2 minutes".
    private static func length(seconds: Int) -> String {
        Duration.seconds(max(1, seconds)).formatted(.units(allowed: [.minutes, .seconds], width: .wide))
    }

    private static func scale(_ options: [String], at index: Int) -> String? {
        options.indices.contains(index) ? options[index] : nil
    }
}
