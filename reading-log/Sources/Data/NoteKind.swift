import Foundation

/// The three things a reader writes down mid-session.
nonisolated enum NoteKind: String, CaseIterable, Identifiable, Codable, Sendable {
    case quote, thought, word

    var id: String { rawValue }

    var title: String {
        switch self {
        case .quote: "Quote"
        case .thought: "Thought"
        case .word: "Word"
        }
    }

    var plural: String {
        switch self {
        case .quote: "Quotes"
        case .thought: "Thoughts"
        case .word: "Words"
        }
    }

    var symbol: String {
        switch self {
        case .quote: "quote.opening"
        case .thought: "bubble.left"
        case .word: "character.book.closed"
        }
    }

    var placeholder: String {
        switch self {
        case .quote: "The line you want to keep…"
        case .thought: "Your thought…"
        case .word: "New word…"
        }
    }
}
