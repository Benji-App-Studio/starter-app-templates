import Foundation

/// Onboarding step 7. Office days bring desk breaks to Home.
enum DailyRoutine: String, ChatChoice, Codable, Sendable {
    case office, home, moving

    var title: String {
        switch self {
        case .office: "I work at a desk"
        case .home: "I spend most of the day at home"
        case .moving: "I move most of the day"
        }
    }
}
