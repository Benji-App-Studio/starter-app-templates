import Foundation

/// The tags a new bakery starts with. People add and remove their own in the app.
enum TagConfig {
    static let starters = ["WORK", "STUDY", "READING", "CREATIVE", "CHORES"]
    static let limit = 8
    static let nameLimit = 12
    /// How a session without a tag is listed in the book.
    static let none = "NO TAG"
}
