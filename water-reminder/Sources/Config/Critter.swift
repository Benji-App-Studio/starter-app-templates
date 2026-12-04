import Foundation

/// A collectible character. The active one is the shape Home fills with the day's drinks.
struct Critter: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let kind: CritterKind
    /// One short line for the collection sheet.
    let line: String

    var imageName: String { "char-\(id)" }
}
