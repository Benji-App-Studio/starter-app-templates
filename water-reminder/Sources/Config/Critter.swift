import Foundation

/// A collectible character. The active one floats on the day's water.
struct Critter: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let kind: CritterKind
    /// One short line for the collection sheet.
    let line: String
    var float = FloatFit()

    var imageName: String { "char-\(id)" }
}
