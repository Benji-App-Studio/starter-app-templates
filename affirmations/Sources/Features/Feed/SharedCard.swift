import Foundation

/// A card handed to the share screen: the words and what they are dressed in.
struct SharedCard: Identifiable, Hashable {
    var id: String { item.id }
    let item: FeedItem
    let theme: CardTheme
}
