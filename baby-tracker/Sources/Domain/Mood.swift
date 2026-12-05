import Foundation

enum Mood: String, Choice {
    case happy, okay, indifferent, sad, angry, weepy, overwhelmed, anxious
    var title: String { rawValue.capitalized }
    var icon: String { "mood-\(rawValue)" }
}
