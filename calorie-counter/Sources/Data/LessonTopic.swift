import Foundation

/// The six themes of the lessons. The raw values are also the answers of the quiz question "learning".
enum LessonTopic: String, CaseIterable, Identifiable {
    case nutrition
    case habits = "buildinghabits"
    case stress = "managingstress"
    case motivation = "stayingmotivated"
    case change = "changingbehaviour"
    case sleep

    var id: String { rawValue }

    var title: String {
        switch self {
        case .nutrition: "What is in food"
        case .habits: "Habits that stay"
        case .stress: "Eating and stress"
        case .motivation: "Keeping at it"
        case .change: "Hunger and cravings"
        case .sleep: "Sleep"
        }
    }

    var symbol: String {
        switch self {
        case .nutrition: "carrot.fill"
        case .habits: "repeat"
        case .stress: "wind"
        case .motivation: "flag.fill"
        case .change: "fork.knife"
        case .sleep: "moon.fill"
        }
    }
}
