import Foundation

enum HomeSheet: Identifiable {
    case create(Folder?)
    case newDeck(Folder?)
    case newFolder
    case rename(Deck)
    case move(Deck)
    case addCards(Deck)
    case tour

    var id: String {
        switch self {
        case .create: "create"
        case .newDeck: "newDeck"
        case .newFolder: "newFolder"
        case .rename(let deck): "rename-\(deck.id)"
        case .move(let deck): "move-\(deck.id)"
        case .addCards(let deck): "add-\(deck.id)"
        case .tour: "tour"
        }
    }
}
