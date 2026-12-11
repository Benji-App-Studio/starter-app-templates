import Foundation

/// The six mini-games, one per skill. Each is a real game with its own rules, a level that rises
/// as you play, a score, a clear end and a results screen.
enum GameKind: String, CaseIterable, Identifiable, Sendable {
    case flashGrid, swiftMatch, inkClash, numberRush, unscramble, nextInLine

    var id: String { rawValue }

    var title: String {
        switch self {
        case .flashGrid: "Flash Grid"
        case .swiftMatch: "Swift Match"
        case .inkClash: "Ink Clash"
        case .numberRush: "Number Rush"
        case .unscramble: "Unscramble"
        case .nextInLine: "Next in Line"
        }
    }

    var category: SkillCategory {
        switch self {
        case .flashGrid: .memory
        case .swiftMatch: .speed
        case .inkClash: .attention
        case .numberRush: .maths
        case .unscramble: .words
        case .nextInLine: .logic
        }
    }

    var artName: String { "game-\(rawValue)" }

    var tagline: String {
        switch self {
        case .flashGrid: "Remember the lit tiles"
        case .swiftMatch: "Same card or not? Quick!"
        case .inkClash: "Read the word, check the ink"
        case .numberRush: "Solve sums against the clock"
        case .unscramble: "Rebuild the jumbled word"
        case .nextInLine: "Find the number that comes next"
        }
    }

    /// The steps on the "How to play" card.
    var howTo: [String] {
        switch self {
        case .flashGrid: [
            "Some tiles light up for a moment.",
            "When they go dark, tap every tile that was lit.",
            "Each level adds tiles and grows the grid. A wrong tap costs a heart; three and the round ends.",
        ]
        case .swiftMatch: [
            "Look at the card, then tap Got it.",
            "For every new card, answer: is it exactly the same as the one before?",
            "Answer fast. A streak multiplies your points; later levels add shapes and colours.",
        ]
        case .inkClash: [
            "A colour word appears, painted in some ink colour.",
            "Tap Yes only if the word names the ink it is painted in.",
            "Ignore what the word says when it fights the ink. More colours join as you level up.",
        ]
        case .numberRush: [
            "Solve the sum on the board.",
            "Tap the right answer of the four.",
            "Sums grow from adding to times tables and two steps as your level rises.",
        ]
        case .unscramble: [
            "Tap the letters in order to spell a real word.",
            "Any real word that uses every letter counts. Tap Clear to start over.",
            "Words get longer every few answers. Skip a word you're stuck on.",
        ]
        case .nextInLine: [
            "Study the row of numbers and find its rule.",
            "Tap the number that comes next.",
            "Rules grow from simple steps to doubling, squares and patterns that alternate.",
        ]
        }
    }

    var skills: [String] {
        switch self {
        case .flashGrid: ["Visual memory", "Working memory", "Concentration"]
        case .swiftMatch: ["Processing speed", "Short-term memory", "Reaction time"]
        case .inkClash: ["Selective attention", "Impulse control", "Focus"]
        case .numberRush: ["Mental arithmetic", "Speed", "Number sense"]
        case .unscramble: ["Vocabulary", "Spelling", "Flexible thinking"]
        case .nextInLine: ["Pattern finding", "Reasoning", "Number sense"]
        }
    }

    /// A clock for timed games; Flash Grid runs on hearts instead.
    var seconds: Int? {
        switch self {
        case .flashGrid: nil
        case .swiftMatch, .inkClash: 45
        case .numberRush, .nextInLine: 60
        case .unscramble: 90
        }
    }

    var lives: Int? { self == .flashGrid ? 3 : nil }

    /// Free without Pro. The game of the day is also free on its day.
    var isFree: Bool {
        switch self {
        case .flashGrid, .inkClash, .numberRush, .nextInLine: true
        case .swiftMatch, .unscramble: false
        }
    }

    /// Points for one stage step; the stage ladder is built on it (see `ScoreStage`).
    var stageStep: Int {
        switch self {
        case .flashGrid: 150
        case .swiftMatch: 200
        case .inkClash: 150
        case .numberRush: 120
        case .unscramble: 150
        case .nextInLine: 100
        }
    }

    /// The score that moves you up from `best`, shown as "Next target".
    func target(after best: Int) -> Int {
        if let next = ScoreStage.allCases.map({ $0.threshold(for: self) }).first(where: { $0 > best }) {
            return next
        }
        return Int((Double(best) * 1.1).rounded(.up))
    }

    /// The game of the day rotates through all six, one per calendar day.
    static func ofTheDay(_ date: Date = .now, calendar: Calendar = .current) -> GameKind {
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        return allCases[day % allCases.count]
    }
}
