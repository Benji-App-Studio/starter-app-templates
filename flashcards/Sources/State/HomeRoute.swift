import Foundation

enum HomeRoute: Hashable {
    case deck(Deck)
    case folder(Folder)
    case archive
    case activity
}
