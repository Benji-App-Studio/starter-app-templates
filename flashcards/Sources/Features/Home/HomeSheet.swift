import Foundation

enum HomeSheet: Identifiable {
    case create
    case newDeck(Folder?)
    case newFolder
    case arrange
    case edit(Deck)
    case move(Deck)
    case addCards(Deck)

    var id: String {
        switch self {
        case .create: "create"
        case .newDeck: "newDeck"
        case .newFolder: "newFolder"
        case .arrange: "arrange"
        case .edit(let deck): "edit-\(deck.id)"
        case .move(let deck): "move-\(deck.id)"
        case .addCards(let deck): "add-\(deck.id)"
        }
    }
}
