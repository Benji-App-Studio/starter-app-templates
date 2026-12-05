import Foundation

/// What a study session starts with.
struct StudyLaunch: Identifiable {
    let id = UUID()
    let deck: Deck
    let cards: [Card]
}
