import Foundation

/// One line of what Premium gives. The paywall puts the one that was asked for first.
struct Benefit: Identifiable {
    enum ID { case decks, folders, starters, looks, speeds, autoplay }

    let id: ID
    let symbol: String
    let title: String
}
