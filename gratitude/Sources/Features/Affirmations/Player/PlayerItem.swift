import Foundation

/// One slide of the affirmation player, from a bundled deck line or a folder card.
struct PlayerItem: Identifiable, Hashable {
    let id = UUID()
    let text: String
    var background: Int = Int(0x4B3A8F)
    var foreground: Int = 0xFFFFFF
    var photo: Data?
    var voiceFile: String?

    /// Long enough to read slowly, longer when a recording plays.
    func duration(voiceLength: TimeInterval?) -> TimeInterval {
        let words = Double(text.split(separator: " ").count)
        let reading = max(4.5, words * 0.45 + 2.5)
        guard let voiceLength else { return reading }
        return max(reading, voiceLength + 1)
    }
}

extension PlayerItem {
    init(_ affirmation: FolderAffirmation) {
        self.init(text: affirmation.text, background: affirmation.background, foreground: affirmation.foreground,
                  photo: affirmation.photo, voiceFile: affirmation.voiceFile)
    }

    /// Deck lines take turns through the card colours.
    static func deck(_ deck: AffirmationDeck) -> [PlayerItem] {
        deck.lines.enumerated().map { index, line in
            PlayerItem(text: line, background: Int(Theme.Card.all[(index + deck.tint) % Theme.Card.all.count]))
        }
    }
}
