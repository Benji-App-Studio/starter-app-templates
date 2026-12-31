import Foundation

/// A statement on a habit card, and what a yes changes in the app.
struct HabitQuestion: Hashable, Identifiable {
    let id: String
    let text: String
    let effect: String
    let symbol: String
    /// The cover whose color the card has.
    let cover: String
}
