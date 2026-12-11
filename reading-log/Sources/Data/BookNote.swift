import Foundation
import SwiftData

/// A quote, a thought or a new word saved for a book. For a word, `text` is the word and
/// `detail` its meaning.
@Model
final class BookNote {
    var book: Book?
    var kindRaw: String
    var text: String
    var detail: String
    var page: Int?
    var createdAt: Date

    init(book: Book?, kind: NoteKind, text: String, detail: String = "", page: Int? = nil, createdAt: Date = .now) {
        self.book = book
        kindRaw = kind.rawValue
        self.text = text
        self.detail = detail
        self.page = page
        self.createdAt = createdAt
    }

    var kind: NoteKind { NoteKind(rawValue: kindRaw) ?? .thought }
}
