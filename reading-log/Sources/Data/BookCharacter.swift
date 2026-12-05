import Foundation
import SwiftData

/// Someone in a book, so the reader can keep the cast straight.
@Model
final class BookCharacter {
    var book: Book?
    var name: String
    var alias: String
    var roleRaw: String
    var about: String
    var createdAt: Date

    init(book: Book?, name: String, alias: String = "", role: CharacterRole = .main, about: String = "", createdAt: Date = .now) {
        self.book = book
        self.name = name
        self.alias = alias
        roleRaw = role.rawValue
        self.about = about
        self.createdAt = createdAt
    }

    var role: CharacterRole { CharacterRole(rawValue: roleRaw) ?? .main }
}
