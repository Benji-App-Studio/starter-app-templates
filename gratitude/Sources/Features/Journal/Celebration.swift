import Foundation

/// What the page after saving a new entry celebrates.
enum Celebration: Equatable {
    case entry(name: String, streak: Int, total: Int)
    case challengeDay(day: Int, total: Int, streak: Int)
}
