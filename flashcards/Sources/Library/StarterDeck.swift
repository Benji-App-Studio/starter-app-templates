import Foundation

/// A ready-made deck bundled with the app. Written by us; nothing is downloaded.
struct StarterDeck: Identifiable, Hashable {
    let id: String
    let title: String
    let category: LibraryCategory
    let art: String
    let emoji: String
    let frontLanguage: String
    let backLanguage: String
    let isPro: Bool
    let about: String
    let cards: [CSVRow]
}
