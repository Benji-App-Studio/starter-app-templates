import Foundation

/// The four questions behind the recommended goal, asked one sheet after another.
enum QuizStep: Int, CaseIterable, Identifiable {
    case sex, weight, activity, weather

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .sex: "Your sex"
        case .weight: "Your weight"
        case .activity: "Your activity"
        case .weather: "Your weather"
        }
    }

    var next: QuizStep? { QuizStep(rawValue: rawValue + 1) }
}
