import Foundation

/// A wish for something in Premium: why the paywall opens, and what to do once it is unlocked.
struct ProRequest: Identifiable {
    enum Reason {
        case overview, decks, folders, deck(StarterDeck), algorithm, cardLook, autoplay
    }

    let id = UUID()
    let reason: Reason
    let continuation: () -> Void
}
