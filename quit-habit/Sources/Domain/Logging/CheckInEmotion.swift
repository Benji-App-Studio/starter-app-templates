import Foundation

/// The six emotions on the daily check-in ring, each with finer words for "More precisely…".
nonisolated enum CheckInEmotion: String, Codable, CaseIterable, Identifiable, Sendable {
    case anger, disgust, enjoyment, calm, fear, sadness

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    var art: Art {
        switch self {
        case .anger: .emotionAngry
        case .disgust: .emotionDisgust
        case .enjoyment: .emotionHappy
        case .calm: .emotionCalm
        case .fear: .emotionAnxious
        case .sadness: .emotionSad
        }
    }

    /// Up to three of these can be picked.
    var details: [String] {
        switch self {
        case .anger: ["Annoyance", "Frustration", "Irritation", "Exasperation", "Resentment"]
        case .disgust: ["Dislike", "Aversion", "Distaste", "Revulsion", "Contempt"]
        case .enjoyment: ["Rejoicing", "Compassion", "Amusement", "Pride", "Gratitude"]
        case .calm: ["Relief", "Peace", "Serenity", "Contentment", "Rest"]
        case .fear: ["Worry", "Nervousness", "Anxiety", "Dread", "Unease"]
        case .sadness: ["Disappointment", "Loneliness", "Discouragement", "Sorrow", "Regret"]
        }
    }

    /// Ideas for "Because…", tapped to fill the note.
    static let becauseSuggestions = ["Work", "Family", "Friends", "Sleep", "Weather", "Health", "Money", "Free time"]
    static let maxDetails = 3
}
