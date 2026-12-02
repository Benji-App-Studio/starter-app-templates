import Foundation

/// The last thing done to the log, kept for a few seconds so it can be undone.
struct DrinkChange: Identifiable {
    enum Kind {
        case added
        case removed
    }

    let id = UUID()
    let kind: Kind
    let amountMl: Int
    let day: String
    let loggedAt: Date
    /// The drink that was added, so Undo can delete exactly that one.
    let drink: Drink?
}
