import Foundation

/// A ready-made deck bundled with the app. Written by us; nothing is downloaded. Its box front is the
/// `DeckCover` with the same id.
struct StarterDeck: Identifiable, Hashable {
    let id: String
    let title: String
    let category: LibraryCategory
    let frontLanguage: String
    let backLanguage: String
    let isPro: Bool
    let about: String
    let cards: [CSVRow]

    var cover: DeckCover { DeckCover.cover(id: id) ?? .standard }
}
