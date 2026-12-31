import Foundation

/// One side of a card: words, a picture, or both.
nonisolated struct CardSide: Hashable, Sendable {
    var text: String
    var photo: Data?

    /// The side as it is kept: without spaces and empty lines around the words.
    var trimmed: CardSide { CardSide(text: text.trimmingCharacters(in: .whitespacesAndNewlines), photo: photo) }

    /// Words that can be read out loud. A flag or a sign alone is not: a voice would say its name, and
    /// that is often the answer.
    var isSpoken: Bool { text.contains { $0.isLetter || $0.isNumber } }

    /// Short enough to type word for word. Nobody can do that with a whole sentence.
    var isTypable: Bool { isSpoken && text.split(whereSeparator: \.isWhitespace).count <= 4 }

    var isEmpty: Bool { trimmed.text.isEmpty && photo == nil }
}

/// What is printed on a card. A copy, so a card can still be drawn while it leaves the screen after it
/// was graded, moved or deleted.
nonisolated struct CardContent: Hashable, Sendable {
    var front: CardSide
    var back: CardSide
}

extension CardContent {
    /// The same card asked from the other side.
    var reversed: CardContent { CardContent(front: back, back: front) }
    var trimmed: CardContent { CardContent(front: front.trimmed, back: back.trimmed) }
    /// Both sides have words or a picture.
    var isComplete: Bool { !front.isEmpty && !back.isEmpty }
    var hasDraft: Bool { !front.isEmpty || !back.isEmpty }
}

extension Card {
    convenience init(content: CardContent, algorithm: Algorithm, createdAt: Date = .now) {
        self.init(front: content.front.text, back: content.back.text, algorithm: algorithm, createdAt: createdAt)
        frontPhoto = content.front.photo
        backPhoto = content.back.photo
    }

    var content: CardContent {
        CardContent(front: CardSide(text: front, photo: frontPhoto), back: CardSide(text: back, photo: backPhoto))
    }

    func update(_ content: CardContent) {
        front = content.front.text
        back = content.back.text
        frontPhoto = content.front.photo
        backPhoto = content.back.photo
    }
}
