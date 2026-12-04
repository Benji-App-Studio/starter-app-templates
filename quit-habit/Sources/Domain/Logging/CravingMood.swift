import Foundation

/// "How did you feel?" on the craving forms.
nonisolated enum CravingMood: String, Codable, CaseIterable, Identifiable, Sendable {
    case stressed, lonely, happy, bored, excited, down, angry, anxious

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    var art: Art {
        switch self {
        case .stressed: .emotionStressed
        case .lonely: .emotionLonely
        case .happy: .emotionHappy
        case .bored: .emotionBored
        case .excited: .emotionExcited
        case .down: .emotionSad
        case .angry: .emotionAngry
        case .anxious: .emotionAnxious
        }
    }
}
