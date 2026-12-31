import Foundation

enum Mood: String, Choice {
    case happy, okay, indifferent, sad, angry, weepy, overwhelmed, anxious
    /// The short word fits under its face; the saved value keeps the long one.
    var title: String { self == .indifferent ? "Neutral" : rawValue.capitalized }
    var icon: String { "mood-\(rawValue)" }
}
