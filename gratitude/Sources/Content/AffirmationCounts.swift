import Foundation

extension AffirmationLibrary {
    /// Every bundled affirmation, for copy like "62 affirmations".
    static var totalCount: Int {
        decks.reduce(0) { $0 + $1.lines.count }
    }

    /// Section titles in the order the decks list them.
    static var sections: [String] {
        decks.map(\.section).reduce(into: []) { titles, title in
            if !titles.contains(title) { titles.append(title) }
        }
    }

    static func deck(_ id: String) -> AffirmationDeck? {
        decks.first { $0.id == id }
    }
}
