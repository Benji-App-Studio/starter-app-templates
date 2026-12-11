import Foundation

/// Onboarding step 13 and the calories step. Used for the calorie estimate.
enum Sex: String, ChatChoice, Codable, Sendable {
    case female, male, other

    var title: String {
        switch self {
        case .female: "Female"
        case .male: "Male"
        case .other: "Other"
        }
    }
}
