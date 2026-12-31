import Foundation

/// Set in Profile. Used for the calorie estimate.
enum Sex: String, AnswerChoice, Codable, Sendable {
    case female, male, other

    var title: String {
        switch self {
        case .female: "Female"
        case .male: "Male"
        case .other: "Other"
        }
    }
}
