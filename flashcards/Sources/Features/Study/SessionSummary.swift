import Foundation

/// The numbers and words on the finish page, taken once from the session.
struct SessionSummary {
    struct Return: Identifiable {
        let days: Int
        let count: Int
        var id: Int { days }

        var label: String {
            switch days {
            case ..<1: "Later today"
            case 1: "Tomorrow"
            default: "In \(days) days"
            }
        }
    }

    let learned: Int
    let rightFirstTime: Int
    let missed: [CardContent]
    /// When the cards of this session come back, soonest first.
    let returns: [Return]
    /// The decks of the session with the most cards first, three at most.
    let decks: [(cover: DeckCover, name: String)]

    init(session: StudySession, calendar: Calendar = .current, now: Date = .now) {
        learned = session.learned.count
        rightFirstTime = session.rightFirstTime
        missed = session.missed.map(\.content)
        let today = calendar.startOfDay(for: now)
        let days = session.seen.compactMap { card in
            card.due.map { max(0, calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: $0)).day ?? 0) }
        }
        returns = Dictionary(grouping: days, by: \.self)
            .map { Return(days: $0.key, count: $0.value.count) }
            .sorted { $0.days < $1.days }
        decks = Dictionary(grouping: session.seen.compactMap(\.deck), by: \.self)
            .sorted { ($0.value.count, $1.key.sortIndex) > ($1.value.count, $0.key.sortIndex) }
            .prefix(3)
            .map { ($0.key.cover, $0.key.name) }
    }

    var headline: String { learned == 1 ? "1 card done" : "\(learned) cards done" }

    var detail: String {
        if learned == 0 { return "The cards you missed come back later today." }
        if learned == 1 && missed.isEmpty { return "Right the first time." }
        if rightFirstTime == learned && missed.isEmpty { return "All of them right the first time." }
        if learned == 1 { return "Missed once, then right." }
        return "\(rightFirstTime) of \(learned) right the first time."
    }
}
