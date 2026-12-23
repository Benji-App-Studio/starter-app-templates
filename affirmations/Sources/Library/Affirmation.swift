import Foundation

/// One line from the bundled library (`Resources/Library/affirmations.json`).
struct Affirmation: Identifiable, Hashable, Codable, Sendable {
    let id: String
    /// A `LibraryCategory` id.
    let category: String
    /// May contain `{name}`, which is replaced with the person's name.
    let text: String
    /// Zodiac lines only: the sign they were written for.
    var sign: String?
    /// "female" or "male" on the few gendered lines.
    var audience: String?

    static let nameToken = "{name}"

    var needsName: Bool { text.contains(Self.nameToken) }

    func rendered(name: String) -> String {
        text.replacingOccurrences(of: Self.nameToken, with: name)
    }
}
